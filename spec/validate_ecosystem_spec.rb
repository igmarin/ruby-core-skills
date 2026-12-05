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
      FileUtils.rm(File.join(root, 'skills/triage-bug/SKILL.md'))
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
end
