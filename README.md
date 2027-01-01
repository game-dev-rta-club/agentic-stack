# agentic-stack

AIエージェントと仕事を進めるためのスキル集です。Claude Code と Codex で使えます。

## task-preparation で着手前に整理すること

「一緒にゲームを作ってほしい」のように、まだ考えがまとまっていない段階から依頼できます。[task-preparation](skills/task-preparation/SKILL.md) を使うと、エージェントが着手前の対話で次の二つを整理します。

- **実現したいこと（What）**　何を、何のために、どこまで作るか。
- **クオリティライン（How good）**　どんな仕上がりを目指し、何と比べて確かめるか。

仕上がりを言葉にしづらいときは、エージェントが見本を探したり、小さな試作品を用意したりします。目的と仕上がりがすでに明確なら、そのまま制作に移ります。

制作中はエージェントが実物と見本を比べ、差の大きいところから直します。依頼者は、できあがったものを見てレビューできます。

## 課題に気づいたとき

依頼者から指摘を受けたときや、作業中に自分で課題を見つけたときは、初回から [problem-analysis](skills/problem-analysis/SKILL.md) を使えます。理想と実際の差が生まれた経緯を調べ、根本原因を一つに絞り、修正と確認の手順を決めます。

たとえば、原稿に「金曜17時まで」とあるのに、プレビューでは「金曜まで」と表示されたとします。この事例を残しておくと、再発防止の効果を確かめられます。時刻を削る処理が原因なら、まずその処理を直し、最後に元の原稿からプレビューを作り直して「17時」が表示されるかを確かめます。

**直したいスキルが決まっている場合**は、[skill-improvement](skills/skill-improvement/SKILL.md) を使います。たとえば算数のヒントが「もう一度考えてみよう」だけなら、どの指示が影響したかを確かめて書き換えます。旧版と新版を別々の会話で試し、子どもが自分で解くための手がかりを示せるか、答え合わせにも応じられるかを比べます。

原因を調べてスキルに改善点が見つかったときは、二つを続けて使えます。改善をいつ始めるか、誰が変更をレビューして反映するかは利用先のプロジェクトで決めます。

## 返信の前にひといきつく

[thoughtful-reply](skills/thoughtful-reply/SKILL.md) を使うと、エージェントは返信の要点を途中経過として一度チャットに書き出し、返答や実装が依頼の目的に沿っているかを振り返ります。変更を伴う場合は、影響の見落としや過剰な対応がないかも確かめます。

## プロジェクトで使う

導入方法を一つ選んでください。どちらも対象のプロジェクト内だけに設定します。同名のスキルがすでにある場合は、まずその内容と導入方法を確認してください。

### 一つのプロジェクトで試す

上の説明から使いたいスキルのリンクを開き、GitHub の「Download raw file」で `SKILL.md` を保存します。プロジェクトのルートを起点に、ツールごとにスキルと同じ名前のフォルダを作り、ファイルを置きます。

- Codex　`.agents/skills/<スキル名>/SKILL.md`
- Claude Code　`.claude/skills/<スキル名>/SKILL.md`

たとえば Codex で着手前の対話を試すなら、`.agents/skills/task-preparation/SKILL.md` に置きます。この方法では、更新時もファイルを入れ替えます。

### チームで同じ版を使う

Git の submodule で使う版を固定し、両ツールから同じファイルを参照します。以下は macOS・Linux・WSL 向けです。

1. このリポジトリの「Code」から HTTPS の URL をコピーします。
2. 導入先の Git プロジェクトのルートで、次の一行を実行します。入力を求められたら URL を貼り付けてください。

```sh
printf 'URL > ' && IFS= read -r url && git submodule add -- "$url" .agentic-stack
```

取得が成功したら、次のコマンドでリンクを作成します。必要なスキルだけを導入する場合は、`for` 行に使いたい名前だけを残してください。

```sh
mkdir -p .agents/skills .claude/skills
for skill in task-preparation problem-analysis skill-improvement thoughtful-reply; do
  ln -s "../../.agentic-stack/skills/$skill" .agents/skills/
  ln -s "../../.agentic-stack/skills/$skill" .claude/skills/
  git add ".agents/skills/$skill" ".claude/skills/$skill"
done
git add .gitmodules .agentic-stack
```

変更を確認して、導入先のプロジェクトでコミットします。ほかのメンバーは clone や pull の後に、プロジェクトのルートで記録済みの版を取得します。

```sh
git submodule update --init -- .agentic-stack
```

## 使い始める

プロジェクト内で新しいセッションを開き、Codex では `$`、Claude Code では `/` に続けてスキル名を入力します。たとえば `$task-preparation` や `/problem-analysis` が候補に表示されるか確認します。リンクで導入したスキルは、両ツールで認識されていても `gh skill list` に表示されないことがあります。

普段の会話からも使いたいときは、[instructions/agentic-stack/AGENTS.md](instructions/agentic-stack/AGENTS.md) にまとめた呼び出し条件を使います。

`instructions/` をコピーする場合は、ほかのパッケージと共存できるように `instructions/agentic-stack/AGENTS.md` の階層を保ちます。ルートの指示から参照するかは導入先で決めます。

上記の submodule で全スキルを導入した場合は、プロジェクトのルートから同じ版の指示を直接参照できます。

- Codex では、既存の `AGENTS.md` や `AGENTS.override.md` がない場合に、`ln -s .agentic-stack/instructions/agentic-stack/AGENTS.md AGENTS.md` でリンクを作ります。
- Claude Code では、`CLAUDE.md` に `@.agentic-stack/instructions/agentic-stack/AGENTS.md` を一行で書きます。

一部のスキルだけを使う場合や、既存の指示に追記したい場合は、必要な項目だけを `AGENTS.md`（Codex）や `CLAUDE.md`（Claude Code）にコピーします。更新時はコピーした部分をスキルと同じ版の `instructions/agentic-stack/AGENTS.md` と見比べてください。

「一緒にゲームを作ってほしい」と依頼してみてください。最初の返事で、着手前に決める二つのことと、今答える一つの質問が分かるかを確認できます。自動での呼び出しはエージェントの判断に依存します。

## チームで使う版を更新する

submodule で導入した場合は、更新担当者が `git -C .agentic-stack status --short` で手元の変更がないことを確認してから、次のコマンドで `main` の最新版を取得します。

```sh
git -C .agentic-stack fetch origin main &&
git -C .agentic-stack checkout --detach FETCH_HEAD &&
git diff --submodule=log -- .agentic-stack
```

差分を確認し、新しいセッションで試してから、`git add .agentic-stack` で導入先のコミットに含めます。ほかのメンバーは pull 後に、導入時と同じ `git submodule update --init -- .agentic-stack` を実行します。

導入済みのプロジェクトにスキルを追加する場合は、更新後に導入手順の `for` 行に追加するスキル名だけを残して、リンク作成のブロックを実行します。

**旧版からの移行**　`environment-improvement` は `problem-analysis` に改名しました。ファイルをコピーして使っている場合は、フォルダ名を変更し、`SKILL.md` を新版に入れ替えます。シンボリックリンクの場合は、リンク名と参照先の両方を変更します。`AGENTS.md` や `CLAUDE.md` に書いた旧名も更新してください。

## スキルを改善する

`skills/<名前>/SKILL.md` が各スキルの正本です。[instructions/agentic-stack/AGENTS.md](instructions/agentic-stack/AGENTS.md) には、各スキルの `name` と `description` を原文のまま名前順に並べます。

スキルを追加・削除・改名したときや、`description` を変更したときは、リポジトリのルートで次のコマンドを実行し、生成した一覧も一緒にコミットしてください。Ruby の標準ライブラリだけで実行できます。

```sh
ruby scripts/update-instructions.rb
```

GitHub Actions はプルリクエストと `main` への push で一覧の更新漏れを検出します。手元でも `ruby scripts/update-instructions.rb --check` でファイルを書き換えずに確認できます。

実際の依頼で困った点をもとに小さく変更し、前の会話を知らない新しいセッションで試します。変更を提案するときは、困っていたことと、試して分かったことを添えてください。

[Claude Code のスキル](https://code.claude.com/docs/en/skills) · [Codex のスキル](https://learn.chatgpt.com/docs/build-skills) · [Agent Skills 仕様](https://agentskills.io/specification)
