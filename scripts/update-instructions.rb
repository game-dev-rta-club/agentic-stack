# frozen_string_literal: true

require "fileutils"
require "yaml"

abort "Usage: ruby scripts/update-instructions.rb [--check]" unless ARGV.empty? || ARGV == ["--check"]

Dir.chdir(File.expand_path("..", __dir__))
target = "instructions/agentic-stack/AGENTS.md"

skills = Dir.glob("skills/*/SKILL.md").map { |path| File.dirname(path) }
entries = skills.sort.map do |folder|
  path = File.join(folder, "SKILL.md")
  source = File.read(path, encoding: "bom|utf-8")
  header = source[/\A---[ \t]*\r?\n(.*?)^---[ \t]*\r?$/m, 1]
  abort "#{path} に YAML フロントマターがありません。" unless header

  meta = YAML.safe_load(header, filename: path)
  unless meta.is_a?(Hash) && meta["name"] == File.basename(folder)
    abort "#{path} の name をフォルダ名に合わせてください。"
  end

  description = meta["description"]
  unless description.is_a?(String) && !description.strip.empty?
    abort "#{path} に description を記入してください。"
  end

  "- `#{meta['name']}` — #{description.chomp.gsub(/\n(?=.)/, "\n  ")}"
end

contents = <<~MD
  ## agentic-stack のスキル

  今の依頼や作業に合うスキルがあれば、使ってみてください。

  #{entries.join("\n")}
MD

if ARGV == ["--check"]
  unless File.file?(target) && File.read(target, encoding: "utf-8") == contents
    abort "#{target} が最新ではありません。ruby scripts/update-instructions.rb で更新してください。"
  end
else
  FileUtils.mkdir_p(File.dirname(target))
  File.write(target, contents)
end
