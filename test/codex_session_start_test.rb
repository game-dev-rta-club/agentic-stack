# frozen_string_literal: true

require "minitest/autorun"
require "tmpdir"
require_relative "../hooks/agentic-stack/codex-session-start"
require_relative "../hooks/agentic-stack/setup"

class CodexSessionStartTest < Minitest::Test
  def setup
    @root = File.realpath(Dir.mktmpdir("agentic-stack"))
    @base = File.join(@root, ".agents/skills")
    @skills = []
    @settings = File.join(@root, ".codex/hooks.json")
    @script = File.join(@root, CodexHookSetup::SCRIPT)
    FileUtils.mkdir_p(File.dirname(@script))
    FileUtils.touch(@script)
  end

  def teardown
    FileUtils.remove_entry(@root)
  end

  def skill(name, disable: nil, allow: nil, enabled: true, scope: "repo")
    folder = File.join(@base, name)
    FileUtils.mkdir_p(folder)
    path = File.join(folder, "SKILL.md")
    meta = { "name" => name, "description" => "Try #{name}" }
    meta["disable-model-invocation"] = disable unless disable.nil?
    File.write(path, YAML.dump(meta) + "---\nBody for #{name}\n")
    unless allow.nil?
      FileUtils.mkdir_p(File.join(folder, "agents"))
      File.write(File.join(folder, "agents/openai.yaml"),
                 YAML.dump("policy" => { "allow_implicit_invocation" => allow }))
    end
    @skills << { "scope" => scope, "enabled" => enabled, "path" => File.realpath(path) }
    path
  end

  def context
    CodexSessionStart.context(@root, @skills)
  end

  def test_nine_combinations_either_veto_wins
    [nil, true, false].product([nil, true, false]).each_with_index do |(disable, allow), i|
      skill("entry-#{i}", disable: disable, allow: allow)
    end
    assert_equal %w[entry-0 entry-1 entry-6 entry-7], context.scan(/- `([^`]+)`/).flatten
    refute_includes context, "Body"
  end

  def test_empty_disabled_and_non_project_skills_are_silent
    assert_nil context
    skill("personal", scope: "user")
    skill("disabled", enabled: false)
    skill("manual", allow: false)
    skill("undiscovered")
    @skills.pop
    assert_nil context
    CodexSessionStart.stub(:installed, @skills) do
      assert_silent { CodexSessionStart.run(@root) }
    end
  end

  def test_a_broken_skill_does_not_hide_the_rest
    skill("valid")
    skill("invalid-flag", disable: "false")
    skill("invalid-policy", allow: "true")
    File.write(skill("truncated"), "---\nname: [\n---\n")
    File.write(skill("no-header"), "not a skill")
    File.write(skill("invalid-config", allow: true).sub("SKILL.md", "agents/openai.yaml"), "policy: [")
    File.unlink(skill("gone"))
    assert_equal ["valid"], context.scan(/- `([^`]+)`/).flatten
  end

  def test_bot_symlinks_and_editing_a_description
    FileUtils.mkdir_p(File.join(@root, "skills"))
    FileUtils.mkdir_p(File.dirname(@base))
    File.symlink("../skills", @base)
    skill("zebra")
    path = skill("alpha")
    assert_includes context, "Try alpha"
    File.write(path, "---\r\nname: alpha\r\ndescription: >\r\n  改訂した\r\n  説明\r\n---\r\n本文\r\n")
    assert_equal ["- `alpha` — 改訂した 説明", "- `zebra` — Try zebra"], context.lines.last(2).map(&:chomp)
  end

  def test_hook_protocol_and_failure_when_effective_settings_are_unknown
    skill("example")
    CodexSessionStart.stub(:installed, @skills) do
      out, err = capture_io { CodexSessionStart.run(@root) }
      assert_empty err
      assert_equal({ "hookSpecificOutput" => { "hookEventName" => "SessionStart", "additionalContext" => context } },
                   JSON.parse(out))
    end
    CodexSessionStart.stub(:installed, ->(*) { raise Timeout::Error }) do
      out, err = capture_io { CodexSessionStart.run(@root) }
      assert_empty out
      assert_match(/省略/, err)
    end
  end

  def test_registered_command_from_a_project_subdirectory
    skill("visible")
    skill("hidden", enabled: false)
    FileUtils.cp(File.expand_path("../" + CodexHookSetup::SCRIPT, __dir__), @script)
    CodexHookSetup.install(@root)
    command = JSON.parse(File.read(@settings)).dig("hooks", "SessionStart", 0, "hooks", 0, "command")
    nested = File.join(@root, "nested folder")
    FileUtils.mkdir_p(nested)
    assert system("git", "init", "--quiet", @root)

    # Exercise the actual subprocess protocol without a Codex account or model.
    executable = File.join(@root, "codex")
    File.write(executable, <<~'RUBY')
      #!/usr/bin/env ruby
      require "json"
      abort unless ARGV == ["app-server"]
      STDOUT.sync = true
      init = JSON.parse(STDIN.readline)
      abort unless init["method"] == "initialize"
      puts JSON.generate(id: init["id"], result: {})
      abort unless JSON.parse(STDIN.readline)["method"] == "initialized"
      request = JSON.parse(STDIN.readline)
      abort unless request["method"] == "skills/list" && request["params"]["cwds"] == [Dir.pwd]
      puts JSON.generate(method: "notification")
      puts JSON.generate(id: request["id"], result: { data: [{ skills: JSON.parse(ENV.fetch("TEST_SKILLS")) }] })
    RUBY
    File.chmod(0o755, executable)
    env = { "PATH" => @root + File::PATH_SEPARATOR + ENV.fetch("PATH"), "TEST_SKILLS" => JSON.generate(@skills) }
    out, err, status = Open3.capture3(env, "sh", "-c", command, chdir: nested)
    assert status.success?, err
    refute_empty out, err
    assert_equal context, JSON.parse(out).dig("hookSpecificOutput", "additionalContext")
  end

  def test_real_skill_headers
    files = Dir.glob(File.expand_path("../skills/*/SKILL.md", __dir__))
    refute_empty files
    files.each do |file|
      header = File.read(file, encoding: "bom|utf-8")[/\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?$/m, 1]
      refute_nil header, file
      meta = YAML.safe_load(header)
      assert_equal File.basename(File.dirname(file)), meta["name"], file
      assert_kind_of String, meta["description"], file
      refute_empty meta["description"].strip, file
    end
  end

  def test_thoughtful_reply_ships_its_review_guide
    folder = File.expand_path("../skills/thoughtful-reply", __dir__)
    guide = "references/review.md"
    assert_includes File.read(File.join(folder, "SKILL.md")), "](#{guide})"
    refute_empty File.read(File.join(folder, guide)).strip
  end

  def test_setup_is_idempotent_and_keeps_other_hooks
    FileUtils.mkdir_p(File.dirname(@settings))
    other = { "matcher" => "resume", "hooks" => [{ "type" => "command", "command" => "echo done" }] }
    File.write(@settings, JSON.generate("hooks" => { "SessionStart" => [other], "Stop" => [] }))
    File.chmod(0o640, @settings)
    assert CodexHookSetup.install(@root)
    content = File.read(@settings)
    assert_equal 0o640, File.stat(@settings).mode & 0o777
    assert_equal({ "SessionStart" => [other, CodexHookSetup::ENTRY], "Stop" => [] }, JSON.parse(content)["hooks"])
    refute CodexHookSetup.install(@root)
    assert_equal content, File.read(@settings)
    assert_equal "^startup$", CodexHookSetup::ENTRY["matcher"]
    refute File.exist?(File.join(@root, ".claude"))
    refute File.exist?(File.join(@root, ".codex/config.toml"))
  end

  def test_setup_does_not_claim_duplicate_hooks_are_ready
    FileUtils.mkdir_p(File.dirname(@settings))
    original = JSON.generate("hooks" => { "SessionStart" => [CodexHookSetup::ENTRY] * 2 })
    File.write(@settings, original)
    assert_raises(RuntimeError) { CodexHookSetup.install(@root) }
    assert_equal original, File.read(@settings)
  end

  def test_setup_preserves_invalid_or_conflicting_settings
    FileUtils.mkdir_p(File.dirname(@settings))
    conflict = JSON.generate("hooks" => { "SessionStart" => [CodexHookSetup::ENTRY.merge("matcher" => "resume")] })
    ["{", "null", '{"hooks":false}', '{"hooks":{"SessionStart":{}}}', conflict].each do |content|
      File.write(@settings, content)
      assert_raises(JSON::ParserError, RuntimeError) { CodexHookSetup.install(@root) }
      assert_equal content, File.read(@settings)
    end
    File.unlink(@settings)
    File.symlink(@script, @settings)
    assert_raises(RuntimeError) { CodexHookSetup.install(@root) }
    assert File.symlink?(@settings)
  end
end
