# frozen_string_literal: true

require "json"
require "fileutils"
require "tempfile"

module CodexHookSetup
  SCRIPT = "hooks/agentic-stack/codex-session-start.rb"
  COMMAND = 'root=$(git rev-parse --show-toplevel 2>/dev/null || pwd) && ruby "$root/' + SCRIPT + '"'
  ENTRY = { "matcher" => "^startup$", "hooks" => [
    { "type" => "command", "command" => COMMAND, "timeout" => 5 }
  ] }.freeze

  module_function

  def install(root)
    dir = File.join(root, ".codex")
    path = File.join(dir, "hooks.json")
    raise "#{SCRIPT} が見つかりません。" unless File.file?(File.join(root, SCRIPT))
    raise "リンク先の設定は変更しません。" if File.symlink?(dir) || File.symlink?(path)
    raise "hooks.json が通常のファイルではありません。" if File.exist?(path) && !File.file?(path)

    original = File.binread(path) if File.file?(path)
    config = original ? JSON.parse(original) : {}
    raise "hooks.json の形式をご確認ください。" unless config.is_a?(Hash)
    hooks = config.fetch("hooks") { config["hooks"] = {} }
    raise "hooks の形式をご確認ください。" unless hooks.is_a?(Hash)
    entries = hooks.fetch("SessionStart") { hooks["SessionStart"] = [] }
    raise "SessionStart の形式をご確認ください。" unless entries.is_a?(Array)
    matching = entries.select { |entry| JSON.generate(entry).include?(SCRIPT) }
    return false if matching == [ENTRY]

    if matching.any?
      raise "同じフックの設定がすでにあります。既存の設定をご確認ください。"
    end
    entries << ENTRY
    FileUtils.mkdir_p(dir)
    Tempfile.create(["hooks", ".json"], dir) do |file|
      file.write(JSON.pretty_generate(config) + "\n")
      file.chmod(File.stat(path).mode & 0o777) if original
      file.close
      raise "hooks.json が変更されました。" unless original == (File.binread(path) if File.exist?(path))
      File.rename(file.path, path)
    end
    true
  end
end

if $PROGRAM_NAME == __FILE__
  abort "使い方: ruby hooks/agentic-stack/setup.rb" unless ARGV.empty?
  begin
    changed = CodexHookSetup.install(File.expand_path("../..", __dir__))
    puts changed ? ".codex/hooks.json に追加しました。" : "設定済みです。"
    puts "Codex でこのフォルダの信頼状態と /hooks の SessionStart を確認してください。登録と承認は別の操作です。"
  rescue StandardError => e
    abort "設定を変更できませんでした。#{e.message}"
  end
end
