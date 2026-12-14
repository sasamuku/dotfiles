---
name: review-renovate
description: Review Renovate PRs. Fix, push, approve or merge only as requested.
disable-model-invocation: false
---

# Review Renovate

対象: $ARGUMENTS。未指定なら `gh pr list --author=app/renovate --state open` で一覧を取得する。

1. `gh pr view <N>` と `gh pr checks <N>` で変更・CIを確認する。
2. リリースノート・CHANGELOG・peer依存の互換性を確認する。patchは簡易、minorは新機能、majorは破壊的変更を重点的に見る。セキュリティ更新を優先する。
3. CI 失敗は原因と競合を調べる。修正を依頼された場合は対象 PR をチェックアウトし、修正後にリポジトリの install・test・build・lint で検証する。push は依頼の範囲に限る。
4. レビューだけなら結果と未確認事項を報告して終える。承認・マージは依頼された操作だけ行う。対象の head で必須 CI の成功と互換性を確認し、pending・失敗・未確認なら進めない。承認は `gh pr review <N> --approve`、マージは `gh pr merge <N> --match-head-commit <検証したSHA>` を使う。
