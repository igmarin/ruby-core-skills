# frozen_string_literal: true
require 'minitest/autorun'
require 'tmpdir'
require 'fileutils'
require 'open3'
require 'rbconfig'

class ValidateEcosystemTest < Minitest::Test
  def test_clean_checkout_validates_without_sibling_repositories
    Dir.mktmpdir do |root|
      source = File.expand_path('..', __dir__)
      %w[scripts skills directory.json].each { |name| FileUtils.cp_r(File.join(source, name), root) }
      output, status = Open3.capture2e(RbConfig.ruby, File.join(root, 'scripts/validate-ecosystem.rb'))
      assert status.success?, output
      assert_includes output, 'Local pack only'
      FileUtils.rm(File.join(root, 'skills/create-service-object/SKILL.md'))
      output, status = Open3.capture2e(RbConfig.ruby, File.join(root, 'scripts/validate-ecosystem.rb'))
      refute status.success?, output
      assert_includes output, 'missing SKILL.md'
    end
  end

  def test_removed_skill_references_fail_outside_changelog_and_migration_table
    Dir.mktmpdir do |root|
      source = File.expand_path('..', __dir__)
      %w[scripts skills directory.json].each { |name| FileUtils.cp_r(File.join(source, name), root) }
      File.write(File.join(root, 'CHANGELOG.md'), "- `tdd-process`: old entry\n")
      File.write(File.join(root, 'README.md'), "# Pack\n\n## Migration\n\n| `skill-router` | `work-router` |\n\n## Next\n")
      File.write(File.join(root, 'notes.md'), "Use `code-review-process` and `skill-router-v2`.\n")
      script = File.join(root, 'scripts/validate-ecosystem.rb')
      output, status = Open3.capture2e(RbConfig.ruby, script)
      assert status.success?, output

      File.write(File.join(root, 'README.md'), "\n## Next\n\nSee `review-process`.\n", mode: 'a')
      output, status = Open3.capture2e(RbConfig.ruby, script)
      refute status.success?, output
      assert_includes output, "README.md:11 references removed skill 'review-process'"
      refute_includes output, 'code-review-process'
    end
  end

  def test_skills_removed_in_3_0_fail_outside_changelog
    Dir.mktmpdir do |root|
      source = File.expand_path('..', __dir__)
      %w[scripts skills directory.json].each { |name| FileUtils.cp_r(File.join(source, name), root) }
      File.write(File.join(root, 'notes.md'), "Use `code-workflow`, then `write-yard-docs`.\n")
      output, status = Open3.capture2e(RbConfig.ruby, File.join(root, 'scripts/validate-ecosystem.rb'))
      refute status.success?, output
      assert_includes output, "notes.md:1 references removed skill 'code-workflow'"
      assert_includes output, "notes.md:1 references removed skill 'write-yard-docs'"
    end
  end

  def test_unstaged_deleted_tracked_doc_is_skipped_and_prefix_headings_are_scanned
    Dir.mktmpdir do |root|
      source = File.expand_path('..', __dir__)
      %w[scripts skills directory.json].each { |name| FileUtils.cp_r(File.join(source, name), root) }
      File.write(File.join(root, 'gone.md'), "temporary\n")
      File.write(File.join(root, 'README.md'), "# Pack\n\n## Migration notes\n\nSee `tdd-process`.\n")
      git = ->(*args) { Open3.capture2e('git', '-C', root, *args) }
      git.call('init', '-q')
      git.call('add', '-A')
      FileUtils.rm(File.join(root, 'gone.md')) # deleted in the working tree, still tracked
      output, status = Open3.capture2e(RbConfig.ruby, File.join(root, 'scripts/validate-ecosystem.rb'))
      refute status.success?, output
      assert_includes output, 'AUDIT STATUS'
      refute_includes output, 'Errno::ENOENT'
      assert_includes output, "README.md:5 references removed skill 'tdd-process'"
    end
  end
end
