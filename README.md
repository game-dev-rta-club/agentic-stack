# agentic-stack

AIエージェントと仕事を進めるためのスキル集です。Claude Code と Codex で使えます。

## action-planning で行動を始める前に計画する

[action-planning](skills/action-planning/SKILL.md) を使うと、エージェントは共同編集者として、次の二つを整理してから行動を始めます。短い返答から、調査、実装、分析、自分で気づいた課題への対応まで、同じ手順で考えます。

- **実現したいこと（What）**　何のために、何を実現したいか。
- **クオリティライン（How good）**　どこまで実現し、どんな水準に届けば十分か。

この二つが Action Plan です。エージェントは必要な情報を集め、自分で最善の案を選んで進めます。依頼者が一緒に考えたいときや、意向が分からず判断によって成果が大きく変わるときは、着手前に案をもとに話し合います。

たとえば、三つの変更をまとめて依頼したら、三つとも目的と仕上がりを整理してから最初の変更に着手します。

## 課題に気づいたとき

依頼者から指摘を受けたときや、作業中に自分で課題を見つけたときは、初回から [problem-analysis](skills/problem-analysis/SKILL.md) を使えます。理想と実際の差が生まれた経緯を調べ、根本原因を一つに絞り、修正と確認の手順を決めます。

たとえば、原稿に「金曜17時まで」とあるのに、プレビューでは「金曜まで」と表示されたとします。この事例を残しておくと、再発防止の効果を確かめられます。時刻を削る処理が原因なら、まずその処理を直し、最後に元の原稿からプレビューを作り直して「17時」が表示されるかを確かめます。

**直したいスキルが決まっている場合**は、[skill-improvement](skills/skill-improvement/SKILL.md) を使います。たとえば算数のヒントが「もう一度考えてみよう」だけなら、どの指示が影響したかを確かめて書き換えます。旧版と新版を別々の会話で試し、子どもが自分で解くための手がかりを示せるか、答え合わせにも応じられるかを比べます。

原因を調べてスキルに改善点が見つかったときは、二つを続けて使えます。改善をいつ始めるか、誰が変更をレビューして反映するかは利用先のプロジェクトで決めます。

## 返信の前にひといきつく

[thoughtful-reply](skills/thoughtful-reply/SKILL.md) は、必要な作業と確認を終えたら、相手が知りたい答えを先に一度チャットで伝え、[見直しの観点](skills/thoughtful-reply/references/review.md) に沿って返答や実装を振り返るためのスキルです。変更の影響や過剰な対応があれば、作業や本回答に反映します。

「訳文だけ」といった指定がある場合や、ひと言で答えが済む場合は本回答だけを返します。要点を別のメッセージとして返せるかは、利用するエージェントや会話の環境にもよります。

## Orca の bot で使う

### 1. インストール対象を選ぶ

[Agent Package Manager for Orca](https://github.com/game-dev-rta-club/orca-agent-package-manager) に `game-dev-rta-club/agentic-stack` を登録します。スキルだけなら初期設定のままで使えます。Codex の会話開始時にスキルの使いどころも伝える場合は、「インストール対象」に `hooks/` を追加します。

### 2. 導入を依頼する

導入先の bot を開き、パッケージ一覧からインストールまたは更新を依頼します。スキルは bot の `skills/` に入り、Codex と Claude Code で共有できます。

- **「コピーと Codex への登録を依頼」と表示される場合**（v0.18.0 以降）は、Claude Code が担当しても Codex 用フックの登録まで依頼に含まれます。Claude Code 自体のフック設定は変わりません。
- **「そのままコピー」と表示される場合**や、以前にファイルをコピーしただけの場合は、次のように依頼してください。

> この bot の `hooks/agentic-stack/` にある2ファイルを確認し、`ruby hooks/agentic-stack/setup.rb` で Codex 用フックを登録してください。登録と承認の状態を分けて教えてください。

### 3. 登録と承認を確認する

Package Manager の「最新」は配布ファイルの照合結果です。`hooks/` を選んだら、bot のルートにある `.codex/hooks.json` に `agentic-stack` の `SessionStart` が1件だけ登録されたことを確認します。

Codex でこの bot のフォルダを信頼し、`/hooks` でコマンドを確認して[承認](https://learn.chatgpt.com/docs/hooks#review-and-trust-hooks)します。次に始める新しい会話からスキルの一覧が入ります。スキルだけを更新した場合、フックの再登録は不要です。

## プロジェクトで使う

### スキルを導入する

Node.js と Git が使える環境で、導入先のプロジェクトのルートから [skills CLI](https://github.com/vercel-labs/skills) を実行します。同名のスキルがある場合は、先に下の更新手順を確認してください。

```sh
npx --yes skills@1.13.1 add game-dev-rta-club/agentic-stack \
  --agent codex claude-code --copy --skill '*' --yes --no-gitignore
```

Codex 用の `.agents/skills/` と Claude Code 用の `.claude/skills/` にスキルが入り、ルートに `skills-lock.json` ができます。一部だけ試す場合は `--skill '*'` を、たとえば `--skill action-planning` に替えます。

プロジェクト内で新しい会話を開き、Codex では `$action-planning`、Claude Code では `/action-planning` が候補に出るか確かめてください。

### Codex の会話開始時に使いどころを伝える（任意）

[SessionStart フック](https://learn.chatgpt.com/docs/hooks#sessionstart) を使うと、新しい会話を始めたときに一度だけ、プロジェクトで使えるスキルの名前と説明が Codex に届きます。どれを使うかは Codex が依頼に応じて判断します。Claude Code の動作や、各スキルの本文は変わりません。

スキルとフックは別々に導入します。以下は macOS・Linux・WSL で、Git、Ruby、Codex CLI を利用できる場合の手順です。[フック本体](hooks/agentic-stack/codex-session-start.rb) と [設定用スクリプト](hooks/agentic-stack/setup.rb) を確認してから、導入先のルートで実行します。`../agentic-stack` はこのリポジトリを取得した場所に合わせてください。

```sh
mkdir -p hooks
cp -R ../agentic-stack/hooks/agentic-stack hooks/
ruby hooks/agentic-stack/setup.rb
```

1. `.codex/hooks.json` に `agentic-stack` の `SessionStart` が1件あることを確認します。既存のフックは残り、同じ設定を再度追加しても重複しません。重複や競合があるときは既存の設定を保持して停止します。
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

旧名 `task-preparation` から更新する場合は、新しい `action-planning` の導入を確認し、指示やリンクの参照先を切り替えてください。旧名のコピーやリンクが残った場合は、手元の変更を確認してから旧名の分だけを外し、`skills-lock.json` も確認します。

以前の submodule を使い続ける場合は、`.agentic-stack` の参照先を更新し、ほかのメンバーは pull 後に `git submodule update --init -- .agentic-stack` を実行してください。旧版のスキル一覧への参照やリンクが残っている場合は、その部分だけを外します。旧名 `environment-improvement` の参照は `problem-analysis` に変更してください。

## スキルを改善する

`skills/<名前>/SKILL.md` が各スキルの正本です。実際の依頼で困った点をもとに小さく変更し、前の会話を知らない新しいセッションで試します。変更を提案するときは、困っていたことと、試して分かったことを添えてください。

`ruby test/codex_session_start_test.rb` でスキルの名前と説明、フックの対象、設定の追加を検証できます。プルリクエストと `main` への push でも同じテストが動きます。

[Claude Code のスキル](https://code.claude.com/docs/en/skills) · [Codex のスキル](https://learn.chatgpt.com/docs/build-skills) · [Agent Skills 仕様](https://agentskills.io/specification)
