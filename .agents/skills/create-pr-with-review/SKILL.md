---
name: create-pr-with-review
description: Review local changes with independent specialists, fix findings, then create a PR using create-pr.
disable-model-invocation: false
---

# Create PR with Review

## 対象の確認

- base は実際の取り込み先に合わせる。指定がなければ `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name` で既定のブランチを確認する。
- `git branch --show-current`、`git status --short`、`git log <base>..HEAD --oneline` を確認する。未コミットの変更は依頼範囲だけを [commit](../commit/SKILL.md) に従ってコミットし、`git diff <base>...HEAD` をレビューする。
- 空差分なら終了する。PRの目的・背景を1〜3文にまとめ、不明なら確認する。

## 独立したレビュー

[review-pr](../review-pr/SKILL.md) のエージェント一覧と Phase 2〜4 に従う。PR 本文の代わりに目的・背景とコミット一覧を渡し、ローカルの base/head SHA を使う。GitHub からのレビュー情報の取得・投稿は行わない。

再レビューでも新しい文脈を使い、実装経緯・前回の指摘・修正理由は渡さない。

## 修正ループ (最大3ラウンド)

1. 指摘表を提示する。未確認の範囲を補い、全範囲を確認して指摘がなければ PR 作成へ進む。
2. 通過した指摘は優先度を問わず修正する。PR目的・意図的な設計と衝突する場合は勝手に棄却せずユーザーの判断を得る。
3. ユーザーが棄却した指摘は同ファイル・同根本原因で記録し、以降は集約側で修正対象から除く。reviewerには伝えない。
4. 同じ目的の修正はまとめて検証し、コミットする。前回の head から変わった箇所と影響先を特定し、該当範囲の最新の PR 差分を再レビューする。base が変わった場合や影響範囲を絞れない場合は全体を見直す。

reviewerが失敗した場合は残りの結果で続行し、未実施の観点を明記する。修正がテストを壊すなど完了できなければ中断し、状況・残指摘を報告する。
3ラウンドで収束しなければ残指摘を示し、修正続行かそのままPR作成かをユーザーに確認する。

## PR作成

最終レビュー後に base や head が変わったら手順 4 に沿って再レビューする。[create-pr](../create-pr/SKILL.md) に従う。確認した目的をSummaryの基にし、レビュー修正の経緯は本文に含めない。
