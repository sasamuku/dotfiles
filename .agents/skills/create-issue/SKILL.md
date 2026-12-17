---
name: create-issue
description: Draft and create a GitHub issue using repository templates and user-approved content.
disable-model-invocation: false
---

# Create Issue

引数: $ARGUMENTS。未指定なら会話から起票内容を整理する。

作成結果が不明なときは、[再実行の安全性](../principle-make-operations-idempotent/SKILL.md) に従い、対象リポジトリの記録と承認済みの案を照合する。作成済みならその Issue を使い、親への紐づけなど未完了の操作だけを続ける。

1. 対象リポジトリと `.github/ISSUE_TEMPLATE/` を確認し、適切なテンプレートを優先する。
2. 対象リポジトリに類似 Issue がないか確認する。見つかったらリンク付きで提示し、新規作成・既存への追記・中止をユーザーに確認する。
3. タイトル・本文を作成して提示し、**作成前にユーザー承認を得る**。
4. 承認済み本文を一時ファイルへ保存し、`gh issue create --repo <owner>/<repo> --title "<title>" --body-file <file>` で作成する。IssueのURLを報告する。親の指定があれば、作成のあとに Sub Issue として紐づけ、`gh issue view <番号> --json parent` で紐づいたことを確かめる。紐づけには、番号ではなく Issue の ID を使う: `gh api -X POST repos/<owner>/<repo>/issues/<親の番号>/sub_issues -F sub_issue_id=$(gh api repos/<owner>/<repo>/issues/<番号> --jq .id)`。
