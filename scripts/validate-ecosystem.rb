#!/usr/bin/env ruby
# frozen_string_literal: true

# Ecosystem Integrity Validator
# Defaults to standalone validation. Pass --registry PATH for a sibling-pack audit.

require 'json'
require 'yaml'
require 'pathname'
require 'optparse'
require 'open3'

class EcosystemValidator
  REMOVED_SKILLS = %w[
    skill-router tdd-process refactor-process review-process
    security-review-process respond-to-review test-planning-process
    code-workflow generate-tdd-tasks implement-calculator-pattern define-domain-language
    review-domain-boundaries triage-bug write-yard-docs
    work-router create-prd plan-tickets apply-code-conventions
  ].freeze
  # Whole names only: hyphens count as part of a name, so `code-review-process` does not match.
  REMOVED_SKILL_PATTERN = /(?<![\w-])(?:#{REMOVED_SKILLS.map { |name| Regexp.escape(name) }.join('|')})(?![\w-])/

  def initialize(registry_path: nil)
    @workspace_root = File.expand_path('../..', __dir__)
    @registry_path = registry_path && File.expand_path(registry_path)
  end

  # Validate the local pack manifest and, when requested, its sibling registry.
  # Exits with status 0 when all checks pass and status 1 when validation fails.
  # @return [void]
  def validate
    if @registry_path && !File.exist?(@registry_path)
      puts "FAIL: registry.json not found at #{@registry_path}"
      exit 1
    end

    begin
      if @registry_path
        @registry = JSON.parse(File.read(@registry_path))
      else
        puts 'Local pack only; external dependencies are checked when packaging or with --registry PATH.'
        manifest = JSON.parse(File.read(File.expand_path('../directory.json', __dir__)))
        @registry = { 'packs' => { manifest.fetch('name') => { 'source' => manifest.fetch('name') } } }
      end
      @packs = @registry['packs'] || {}
    rescue JSON::ParserError, IOError, KeyError => e
      source = @registry_path || File.expand_path('../directory.json', __dir__)
      puts "FAIL: Error reading or parsing manifest at #{source}: #{e.message}"
      exit 1
    end

    @repos_info = {}
    @packs.each do |pack_name, pack_config|
      repo_name = pack_config['source'].split('/').last
      repo_path = @registry_path ? File.join(@workspace_root, repo_name) : File.expand_path('..', __dir__)
      unless Dir.exist?(repo_path)
        puts "FAIL: Sibling repository #{repo_name} does not exist at #{repo_path}"
        exit 1
      end
      @repos_info[pack_name] = {
        name: pack_config['source'],
        path: repo_path,
        pack_config: pack_config
      }
    end

    # Load skill manifest for each repository (tile → manifest → directory.json)
    @repos_info.each do |pack_name, repo_info|
      manifest_path = resolve_manifest_path(repo_info)

      unless File.exist?(manifest_path)
        puts "FAIL: skill manifest not found for #{pack_name} (tried tile/manifest/directory.json under #{repo_info[:path]})"
        exit 1
      end
      repo_info[:manifest_path] = manifest_path
      repo_info[:manifest] = JSON.parse(File.read(manifest_path))
    end

    errors = []

    # Check 1: Every declared skill has a directory with SKILL.md
    puts "--- Check 1: Skill Directories and SKILL.md ---"
    errors += validate_skill_directories

    # Check 2: depends_on repos exist
    puts "\n--- Check 2: Pack Dependencies ---"
    errors += validate_dependencies

    # Check 3: No skill name collision within a pack stack
    puts "\n--- Check 3: Skill Key Uniqueness in Pack Stack ---"
    errors += validate_no_collisions

    # Check 4: Agent dependency declarations are resolvable
    puts "\n--- Check 4: Agent Dependencies Resolution ---"
    errors += validate_agent_dependencies

    # Check 5: registry.json packs all resolve
    puts "\n--- Check 5: registry.json Manifest Consistency ---"
    errors += validate_registry_manifest

    # Check 6: No references to removed skills outside CHANGELOG and the README Migration table
    puts "\n--- Check 6: Removed Skill References ---"
    errors += validate_removed_skill_references

    puts "\n========================================="
    if errors.empty?
      puts "AUDIT STATUS: PASS"
      exit 0
    else
      puts "AUDIT STATUS: FAIL"
      errors.each { |e| puts "✗ #{e}" }
      exit 1
    end
  end

  private

  # Prefer pack_config tile path, then pack_config manifest, then directory.json.
  def resolve_manifest_path(repo_info)
    pack_config = repo_info[:pack_config]
    repo_path = repo_info[:path]
    candidates = []

    if pack_config['tile']
      candidates << File.join(repo_path, pack_config['tile'])
    end
    if pack_config['manifest']
      candidates << File.join(repo_path, pack_config['manifest'])
    end
    candidates << File.join(repo_path, 'directory.json')

    candidates.find { |path| File.exist?(path) } || candidates.last
  end

  # Returns array of skill directory paths relative to repo root.
  def skill_dirs_from_manifest(manifest, repo_path)
    skills = manifest['skills']
    case skills
    when String
      Dir.glob('**/SKILL.md', base: File.join(repo_path, skills)).map { |p| File.join(skills, File.dirname(p)) }
    when Array
      skills.map { |s| s.sub(%r{^\./}, '') }
    when Hash
      skills.map do |_name, entry|
        path = entry.is_a?(Hash) ? entry['path'] : entry
        next unless path

        File.dirname(path.sub(%r{^\./}, ''))
      end.compact
    else
      []
    end
  end

  # Returns skill names: Hash keys when present, else basenames of skill dirs.
  def skill_names_from_manifest(manifest, repo_path)
    skills = manifest['skills']
    case skills
    when Hash
      skills.keys
    else
      skill_dirs_from_manifest(manifest, repo_path).map { |d| File.basename(d) }
    end
  end

  def validate_skill_directories
    errors = []
    @repos_info.each do |pack_name, repo_info|
      manifest = repo_info[:manifest]
      dirs = skill_dirs_from_manifest(manifest, repo_info[:path])
      dirs.each do |dir|
        skill_path = File.join(repo_info[:path], dir, 'SKILL.md')
        unless File.exist?(skill_path)
          errors << "Skill directory '#{dir}' in pack '#{pack_name}' is missing SKILL.md"
        end
      end
    end
    errors
  end

  def validate_dependencies
    errors = []
    @packs.each do |pack_name, pack_config|
      depends_on = pack_config['depends_on'] || []
      depends_on.each do |dep_pack|
        unless @packs.key?(dep_pack)
          errors << "Pack '#{pack_name}' in registry depends on unknown pack '#{dep_pack}'"
        end
      end
    end
    errors
  end

  def resolve_stack(pack_name, visited = [])
    return [] if visited.include?(pack_name)
    visited = visited + [pack_name]

    pack_config = @packs[pack_name]
    return [] unless pack_config

    stack = [pack_name]
    depends_on = pack_config['depends_on'] || []
    depends_on.each do |dep_pack|
      stack += resolve_stack(dep_pack, visited)
    end
    stack.uniq
  end

  def validate_no_collisions
    errors = []
    @packs.each_key do |pack_name|
      stack = resolve_stack(pack_name)
      skill_to_repo = {}
      stack.each do |stack_pack|
        repo_info = @repos_info[stack_pack]
        next unless repo_info

        names = skill_names_from_manifest(repo_info[:manifest], repo_info[:path])
        names.each do |skill_name|
          if skill_to_repo.key?(skill_name)
            errors << "Skill '#{skill_name}' is defined in both '#{stack_pack}' (#{repo_info[:name]}) and '#{skill_to_repo[skill_name]}'"
          else
            skill_to_repo[skill_name] = stack_pack
          end
        end
      end
    end
    errors
  end

  def validate_agent_dependencies
    errors = []
    @repos_info.each do |pack_name, repo_info|
      agents_json_path = File.join(repo_info[:path], 'agents.json')
      next unless File.exist?(agents_json_path)

      begin
        agents_data = JSON.parse(File.read(agents_json_path))
      rescue StandardError => e
        errors << "Failed to parse agents.json for '#{pack_name}': #{e.message}"
        next
      end

      agents = agents_data['agents'] || {}
      agents.each do |agent_name, agent_info|
        agent_path = File.join(repo_info[:path], agent_info['path'])
        unless File.exist?(agent_path)
          puts "Checking Agent"; errors << "Agent '#{agent_name}' in '#{pack_name}' has missing SKILL.md at #{agent_path}"
          next
        end

        content = File.read(agent_path)
        match = content.match(/\A---\s*\n(.*?)\n---/m)
        unless match
          puts "Checking Agent"; errors << "Agent '#{agent_name}' in '#{pack_name}' has no YAML front-matter in SKILL.md"
          next
        end

        begin
          front_matter = YAML.safe_load(match[1])
        rescue StandardError => e
          puts "Checking Agent"; errors << "Agent '#{agent_name}' in '#{pack_name}' has invalid YAML front-matter: #{e.message}"
          next
        end

        metadata = front_matter['metadata'] || {}
        dependencies = metadata['dependencies'] || []
        if dependencies.is_a?(Array)
          dependencies.each_with_index do |dep, idx|
            unless dep.is_a?(Hash)
              errors << "Agent '#{agent_name}' in '#{pack_name}' has malformed dependency at index #{idx}: #{dep.inspect}"
              next
            end
            source = dep['source']
            skills = dep['skills'] || []

            target_repo_info = nil
            if source == 'self' || source == repo_info[:name] || source == pack_name
              target_repo_info = repo_info
            else
              target_repo_info = @repos_info.values.find { |r| r[:name] == source || r[:name].split('/').last == source.split('/').last }
            end

            if target_repo_info.nil?
              puts "Checking Agent"; errors << "Agent '#{agent_name}' in '#{pack_name}' depends on unknown source '#{source}'"
              next
            end

            target_names = skill_names_from_manifest(target_repo_info[:manifest], target_repo_info[:path])
            skills.each do |skill_name|
              unless target_names.include?(skill_name)
                puts "Checking Agent"; errors << "Agent '#{agent_name}' in '#{pack_name}' depends on skill '#{skill_name}' from '#{source}', but it is not defined in that source's skill manifest"
              end
            end
          end
        else
          puts "Checking Agent"; errors << "Agent '#{agent_name}' in '#{pack_name}' has invalid 'dependencies' in YAML front-matter (must be a list)"
        end
      end
    end
    errors
  end

  def validate_registry_manifest
    errors = []
    default_stack = @registry['default_stack'] || []
    default_stack.each do |pack|
      unless @packs.key?(pack)
        errors << "Default stack pack '#{pack}' is not defined in packs list"
      end
    end
    errors
  end

  def validate_removed_skill_references
    root = File.expand_path('..', __dir__)
    errors = []
    doc_files(root).each do |relative|
      next if relative == 'CHANGELOG.md'

      in_migration = false
      File.foreach(File.join(root, relative)).with_index(1) do |line, number|
        in_migration = line.strip == '## Migration' if relative == 'README.md' && line.start_with?('## ')
        next if in_migration

        line.scan(REMOVED_SKILL_PATTERN).uniq.each do |name|
          errors << "#{relative}:#{number} references removed skill '#{name}'"
        end
      end
    end
    errors
  end

  # Tracked .md/.json files; falls back to a glob when the pack is not a git checkout.
  def doc_files(root)
    if File.exist?(File.join(root, '.git'))
      output, status = Open3.capture2('git', '-C', root, 'ls-files', '-z', '--', '*.md', '*.json')
      # Skip tracked files deleted in the working tree so the audit reports instead of aborting.
      return output.split("\0").select { |path| File.file?(File.join(root, path)) } if status.success?
    end
    Dir.glob('**/*.{md,json}', base: root)
  end
end

if __FILE__ == $PROGRAM_NAME
  options = {}
  OptionParser.new do |parser|
    parser.on('--registry PATH', 'Audit an explicit sibling-pack registry') { |path| options[:registry_path] = path }
  end.parse!
  EcosystemValidator.new(**options).validate
end
