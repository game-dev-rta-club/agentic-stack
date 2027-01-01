# frozen_string_literal: true

require "json"
require "open3"
require "timeout"
require "yaml"

module CodexSessionStart
  module_function

  # Ask Codex about the effective settings, including disabled names and paths.
  # This starts no thread or model turn.
  def rpc(input, output, id, method, params)
    input.puts(JSON.generate(id: id, method: method, params: params))
    input.flush
    loop do
      message = JSON.parse(output.readline)
      next unless message["id"] == id
      return message.fetch("result")
    end
  end

  def installed(cwd)
    Open3.popen2("codex", "app-server", chdir: cwd, err: File::NULL) do |input, output, process|
      begin
        Timeout.timeout(3) do
          rpc(input, output, 1, "initialize", clientInfo: { name: "agentic_stack", version: "1" })
          input.puts(JSON.generate(method: "initialized"))
          result = rpc(input, output, 2, "skills/list", cwds: [cwd], forceReload: true)
          result.fetch("data").first.fetch("skills")
        end
      ensure
        input.close
        Process.kill("KILL", process.pid) unless process.join(0.5)
      end
    end
  end

  def row(folder, enabled)
    path = File.join(folder, "SKILL.md")
    return unless File.file?(path) && enabled.include?(File.realpath(path))

    header = File.read(path, encoding: "bom|utf-8")[/\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?$/m, 1]
    meta = header && YAML.safe_load(header)
    return unless meta.is_a?(Hash) && meta.fetch("disable-model-invocation", false) == false

    config = File.join(folder, "agents/openai.yaml")
    if File.exist?(config) || File.symlink?(config)
      return unless File.file?(config)
      settings = YAML.safe_load(File.read(config, encoding: "bom|utf-8"))
      policy = settings.is_a?(Hash) && settings.fetch("policy", {})
      return unless policy.is_a?(Hash) && policy.fetch("allow_implicit_invocation", true) == true
    end

    name = meta["name"]
    description = meta["description"]
    return unless name == File.basename(folder) && description.is_a?(String) && !description.strip.empty?

    "- `#{name}` — #{description.split.join(' ')}"
  rescue SystemCallError, Psych::Exception, ArgumentError, EncodingError
    # A broken skill must not prevent other skills from being listed.
    nil
  end

  def context(root, skills)
    directory = File.join(root, ".agents/skills")
    return unless File.directory?(directory)
    enabled = skills.select { |s| s["scope"] == "repo" && s["enabled"] == true }
                    .map { |s| File.realpath(s["path"]) rescue nil }.compact
    rows = Dir.children(directory).sort.map { |name| row(File.join(directory, name), enabled) }.compact
    return if rows.empty?

    ["## 利用できるスキル", "", "今の依頼や作業に合うスキルがあれば、使ってみてください。", "", *rows].join("\n")
  end

  def run(root)
    return unless File.directory?(File.join(root, ".agents/skills"))
    text = context(root, installed(Dir.pwd))
    return unless text

    puts JSON.generate(hookSpecificOutput: { hookEventName: "SessionStart", additionalContext: text })
  rescue StandardError
    # Never advertise a skill if Codex's enabled status could not be verified.
    warn "agentic-stack: Codex のスキル一覧を確認できなかったため、案内を省略しました。"
  end
end

CodexSessionStart.run(File.expand_path("../..", __dir__)) if $PROGRAM_NAME == __FILE__
