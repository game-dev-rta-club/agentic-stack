# agentic-stack

AIエージェントと仕事を進めるためのスキル集です。Claude Code と Codex で使えます。

## task-preparation で着手前に整理すること

「一緒にゲームを作ってほしい」のように、まだ考えがまとまっていない段階から依頼できます。[task-preparation](skills/task-preparation/SKILL.md) を使うと、エージェントが着手前の対話で次の二つを整理します。

- **実現したいこと（What）**　何を、何のために、どこまで作るか。
- **クオリティライン（How good）**　どんな仕上がりを目指し、何と比べて確かめるか。

仕上がりを言葉にしづらいときは、エージェントが見本を探したり、小さな試作品を用意したりします。目的と仕上がりがすでに明確なら、そのまま制作に移ります。

制作中はエージェントが実物と見本を比べ、差の大きいところから直します。依頼者は、できあがったものを見てレビューできます。

## プロジェクトで使う

導入方法を一つ選んでください。どちらも対象のプロジェクト内だけに設定します。同名のスキルがすでにある場合は、まずその内容と導入方法を確認してください。

### 一つのプロジェクトで試す

[SKILL.md](skills/task-preparation/SKILL.md) を開き、GitHub の「Download raw file」で保存します。プロジェクトのルートを起点に、使うツールの場所にフォルダを作り、ファイルを置きます。

- Codex　`.agents/skills/task-preparation/SKILL.md`
- Claude Code　`.claude/skills/task-preparation/SKILL.md`

この方法では、更新時もファイルを入れ替えます。

### チームで同じ版を使う

Git の submodule で使う版を固定し、両ツールから同じファイルを参照します。以下は macOS・Linux・WSL 向けです。

1. このリポジトリの「Code」から HTTPS の URL をコピーします。
2. 導入先の Git プロジェクトのルートで、次の一行を実行します。入力を求められたら URL を貼り付けてください。

```sh
printf 'URL > ' && IFS= read -r url && git submodule add -- "$url" .agentic-stack
```

取得が成功したら、次のコマンドでリンクを作成します。

```sh
mkdir -p .agents/skills .claude/skills
ln -s ../../.agentic-stack/skills/task-preparation .agents/skills/
ln -s ../../.agentic-stack/skills/task-preparation .claude/skills/
git add .gitmodules .agentic-stack .agents/skills/task-preparation .claude/skills/task-preparation
```

変更を確認して、導入先のプロジェクトでコミットします。ほかのメンバーは clone や pull の後に、プロジェクトのルートで記録済みの版を取得します。

```sh
git submodule update --init -- .agentic-stack
```

## 使い始める

プロジェクト内で新しいセッションを開き、Codex では `$task-preparation`、Claude Code では `/task-preparation` を入力して、候補に表示されるか確認します。リンクで導入したスキルは、両ツールで認識されていても `gh skill list` に表示されないことがあります。

普段の会話からも使いたいときは、プロジェクトの `AGENTS.md`（Codex）や `CLAUDE.md`（Claude Code）に、使うタイミングを一文添えます。

> 依頼を受けてタスクに取りかかるときや、相談から実行に移るときは、着手前に task-preparation を使ってください。説明や相談だけのときは対象外です。

「一緒にゲームを作ってほしい」と依頼してみてください。最初の返事で、着手前に決める二つのことと、今答える一つの質問が分かるかを確認できます。自動での呼び出しはエージェントの判断に依存します。

## チームで使う版を更新する

submodule で導入した場合は、更新担当者が `git -C .agentic-stack status --short` で手元の変更がないことを確認してから、次のコマンドで `main` の最新版を取得します。

```sh
git -C .agentic-stack fetch origin main &&
git -C .agentic-stack checkout --detach FETCH_HEAD &&
git diff --submodule=log -- .agentic-stack
```

差分を確認し、新しいセッションで試してから、`git add .agentic-stack` で導入先のコミットに含めます。ほかのメンバーは pull 後に、導入時と同じ `git submodule update --init -- .agentic-stack` を実行します。

## スキルを改善する

`skills/<名前>/SKILL.md` が各スキルの正本です。実際の依頼で困った点をもとに小さく変更し、前の会話を知らない新しいセッションで試します。変更を提案するときは、困っていたことと、試して分かったことを添えてください。

[Claude Code のスキル](https://code.claude.com/docs/en/skills) · [Codex のスキル](https://learn.chatgpt.com/docs/build-skills) · [Agent Skills 仕様](https://agentskills.io/specification)
