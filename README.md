# claude-skills

Custom Agent Skills for Claude Code.

[Claude Code](https://docs.claude.com/en/docs/claude-code/overview) で使う自作の [Agent Skills](https://docs.claude.com/en/docs/claude-code/skills) をまとめたリポジトリです。macOS / Linux / Windows で利用できます。

## スキル一覧

| スキル | 概要 |
|---|---|
| [`pr-review-comments-verify`](skills/pr-review-comments-verify/README.md) | GitHub PR のレビュー指摘を取得し、公式ドキュメントを根拠に妥当性を検証して、対応方針を `pr-<番号>-plan.md` にまとめる。コードは変更しない |
| [`pr-review-comments-apply`](skills/pr-review-comments-apply/README.md) | `verify` が作った対応方針ファイルに沿って修正を実装し、テスト・Lint を実行して、レビュアーへの返信案を作る。commit / push / コメント投稿はしない |

### PR レビュー対応の流れ

```
/pr-review-comments-verify 123   # 指摘を検証し pr-123-plan.md を作成
  ↓ 内容を確認し、必要なら方針を修正
/pr-review-comments-apply 123    # 実装対象の指摘だけ実装し、テストして返信案を出力
  ↓ 差分を確認して自分で commit / push、返信を投稿
```

PR 番号を省略すると、現在のブランチに紐づく PR が対象になります。

## 前提

- Claude Code
- [GitHub CLI (`gh`)](https://cli.github.com/)：`gh auth login` で認証済みであること（PR 系スキルで使用）
- Windows のみ：[Git for Windows](https://gitforwindows.org/)（Claude Code が Bash ツールとして Git Bash を使うため）

## インストール

スキルを `~/.claude/skills/`（Windows は `%USERPROFILE%\.claude\skills\`）にコピーすると、すべてのプロジェクトで使えるようになります。

> [!WARNING]
> 同名のスキルがすでにある場合は上書きされます。

### macOS / Linux

```bash
git clone https://github.com/taigamiura/claude-skills.git ~/claude-skills
mkdir -p ~/.claude/skills
cp -R ~/claude-skills/skills/* ~/.claude/skills/
```

### Windows (PowerShell)

```powershell
git clone https://github.com/taigamiura/claude-skills.git $HOME\claude-skills
New-Item -ItemType Directory -Force $HOME\.claude\skills | Out-Null
Copy-Item -Recurse -Force $HOME\claude-skills\skills\* $HOME\.claude\skills\
```

### 一部のスキルだけ入れる

`skills/*` の代わりにスキル名を指定します。

```bash
cp -R ~/claude-skills/skills/pr-review-comments-verify ~/.claude/skills/
```

### 確認

Claude Code を起動し直し、`/pr-review-comments-verify` などが補完候補に出れば完了です。

## 更新

`git pull` してから、インストールのコピーコマンドをもう一度実行します。

```bash
cd ~/claude-skills && git pull
cp -R ~/claude-skills/skills/* ~/.claude/skills/
```

```powershell
git -C $HOME\claude-skills pull
Copy-Item -Recurse -Force $HOME\claude-skills\skills\* $HOME\.claude\skills\
```

## アンインストール

`~/.claude/skills/<スキル名>`（Windows は `%USERPROFILE%\.claude\skills\<スキル名>`）のフォルダを削除します。

## スキルを追加する

1. `skills/<スキル名>/SKILL.md` を作成する（ディレクトリ名と frontmatter の `name` を一致させる）
2. 同じディレクトリに、スキルの内容を説明する `README.md` を日本語で作成する
3. 補助ファイルがあれば同じディレクトリに置く
4. この README の「スキル一覧」に 1 行追加する
5. `~/.claude/skills/` にコピーして動作を確認する

書き方は公式ドキュメントの [Agent Skills](https://docs.claude.com/en/docs/claude-code/skills) を参照してください。

> [!NOTE]
> このリポジトリは Public です。社名・社内 URL・人名・認証情報など、社内固有の情報をスキルに書かないでください。

## ディレクトリ構成

```
claude-skills/
├── skills/
│   ├── pr-review-comments-apply/
│   │   ├── README.md   # スキルの説明
│   │   └── SKILL.md    # Claude が読む指示
│   └── pr-review-comments-verify/
│       ├── README.md
│       ├── SKILL.md
│       └── scripts/
│           └── fetch-pr-review.sh   # レビューコメントの取得（読み取り専用）
├── .gitattributes
└── README.md
```
