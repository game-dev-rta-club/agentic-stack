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

## Orca の bot で使う

1. [Agent Package Manager for Orca](https://github.com/game-dev-rta-club/orca-agent-package-manager)（v0.17.0 以降）に `game-dev-rta-club/agentic-stack` を登録します。Codex にスキルの使いどころも伝えたい場合は、設定の「インストール対象」で `skills/` に加えて `hooks/` を選びます。
2. 導入したい bot を開き、パッケージ一覧で「インストールをbotに依頼」を押します。スキルは bot の `skills/` に入り、Codex と Claude Code から同じファイルを使えます。
3. `hooks/` を選んだ場合は、コピーが終わったら、その bot のホームチャットで次のように依頼してください。

> この bot で agentic-stack の Codex 用フックを使いたいです。`hooks/agentic-stack/` の内容を確認して `ruby hooks/agentic-stack/setup.rb` で登録し、承認状態を教えてください。

Package Manager の「最新」はファイルが配布元と一致しているという意味です。フックの承認は利用する bot ごとに必要です。承認後、新しい Codex の会話を始めると案内が入ります。スキルだけを更新したときは、フックの再登録は不要です。

## プロジェクトで使う

### スキルを導入する

Node.js と Git が使える環境で、導入先のプロジェクトのルートから [skills CLI](https://github.com/vercel-labs/skills) を実行します。同名のスキルがある場合は、先に下の更新手順を確認してください。

```sh
npx --yes skills@1.13.1 add game-dev-rta-club/agentic-stack \
  --agent codex claude-code --copy --skill '*' --yes --no-gitignore
```

Codex 用の `.agents/skills/` と Claude Code 用の `.claude/skills/` にスキルが入り、ルートに `skills-lock.json` ができます。一部だけ試す場合は `--skill '*'` を、たとえば `--skill task-preparation` に替えます。

プロジェクト内で新しい会話を開き、Codex では `$task-preparation`、Claude Code では `/task-preparation` が候補に出るか確かめてください。「一緒にゲームを作ってほしい」と依頼すると、最初の返事で着手前に決める二つのことと、今答える一つの質問を確認できます。

### Codex の会話開始時に使いどころを伝える（任意）

[SessionStart フック](https://learn.chatgpt.com/docs/hooks#sessionstart) を使うと、新しい会話を始めたときに一度だけ、プロジェクトで使えるスキルの名前と説明が Codex に届きます。どれを使うかは Codex が依頼に応じて判断します。Claude Code の動作や、各スキルの本文は変わりません。

スキルとフックは別々に導入します。以下は macOS・Linux・WSL で、Git、Ruby、Codex CLI を利用できる場合の手順です。導入先のルートで実行し、`../agentic-stack` はこのリポジトリを取得した場所に合わせてください。

```sh
mkdir -p hooks
cp -R ../agentic-stack/hooks/agentic-stack hooks/
ruby hooks/agentic-stack/setup.rb
```

1. [フック本体](hooks/agentic-stack/codex-session-start.rb) と、[設定用スクリプト](hooks/agentic-stack/setup.rb) が追加した `.codex/hooks.json` の内容を確認します。既存のフックは残り、同じ設定を再度追加しても重複しません。
2. プロジェクトを信頼したうえで、Codex の `/hooks` から該当する `SessionStart` を[承認](https://learn.chatgpt.com/docs/hooks#review-and-trust-hooks)し、新しい会話を始めます。既存の会話の再開時やメッセージごとの実行はありません。
3. チームで使う場合は `hooks/agentic-stack/` と `.codex/hooks.json` を Git で共有します。承認は各自の環境で行います。スクリプトの更新時も、変更内容を確認してください。

フックはローカルの `codex app-server` に [`skills/list`](https://learn.chatgpt.com/docs/app-server#skills) を問い合わせ、`.agents/skills/<名前>/SKILL.md` にある有効なスキルを調べます。ほかの配布元のスキルも対象です。ユーザー共通のスキルを追加で案内することはありません。対象がない場合や Codex の設定を確認できない場合は一覧を省略します。

#### 手動で使うスキルを一覧から外す

次のどれかに当てはまるスキルは、フックに掲載しません。

| 設定場所 | 一覧から外す設定 |
| --- | --- |
| [Claude Code](https://code.claude.com/docs/en/skills#control-who-invokes-a-skill) の `SKILL.md` 冒頭の YAML | `disable-model-invocation: true` |
| [Codex](https://learn.chatgpt.com/docs/build-skills#optional-metadata) の `agents/openai.yaml` | `policy` の下に `allow_implicit_invocation: false` |
| Codex 本体のスキル設定 | 名前またはパスで `enabled = false` |

両ツールの自動呼び出し設定を省略した場合、有効なスキルは一覧に入ります。Claude Code 側の指定だけでは、Codex 標準の候補に名前が残ります。両ツールとも手動でだけ使いたい場合は、それぞれの自動呼び出し設定を指定してください。

## チームで使う版を更新する

導入コマンドの配布元を `game-dev-rta-club/agentic-stack@コミットSHA` に替えると、指定した版のスキルを取得できます。手元だけのファイルや編集を残すため、更新前には差分とリンク先を確認し、必要なら空の一時フォルダに導入して比較します。両ツールのスキルと `skills-lock.json` の差分を確認し、一緒にコミットします。

スキルを追加したり説明を直したりすると、フックは次の新規会話で最新の内容を読みます。フック自体を更新する場合だけ、`hooks/agentic-stack/` の変更も反映してください。

以前の submodule を使い続ける場合は、`.agentic-stack` の参照先を更新し、ほかのメンバーは pull 後に `git submodule update --init -- .agentic-stack` を実行してください。旧版のスキル一覧への参照やリンクが残っている場合は、その部分だけを外します。旧名 `environment-improvement` の参照は `problem-analysis` に変更してください。

## スキルを改善する

`skills/<名前>/SKILL.md` が各スキルの正本です。実際の依頼で困った点をもとに小さく変更し、前の会話を知らない新しいセッションで試します。変更を提案するときは、困っていたことと、試して分かったことを添えてください。

`ruby test/codex_session_start_test.rb` でスキルの名前と説明、フックの対象、設定の追加を検証できます。プルリクエストと `main` への push でも同じテストが動きます。

[Claude Code のスキル](https://code.claude.com/docs/en/skills) · [Codex のスキル](https://learn.chatgpt.com/docs/build-skills) · [Agent Skills 仕様](https://agentskills.io/specification)
