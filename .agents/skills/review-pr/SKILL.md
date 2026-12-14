---
name: review-pr
description: Review a GitHub PR with parallel specialists, verify and consolidate findings, and optionally post selected comments as a pending review.
disable-model-invocation: false
---

# Review PR

引数: $ARGUMENTS (PR番号・URL、省略時は現在のブランチ)。URL 指定時は対象リポジトリも解決する。

## エージェント一覧

依頼する場面・一次責任はこの表を正本とする。

| エージェント名        | 依頼する場面                                   | 一次責任                                                                     |
| --------------------- | ---------------------------------------------- | ---------------------------------------------------------------------------- |
| `security-reviewer`   | 外部からの入力、認証・認可、秘密情報、外部との通信、依存の追加・更新、権限の設定に触れる | セキュリティ脆弱性 (OWASP Top 10 等。XSS / SQL injection 等の一次責任はここ) |
| `typescript-reviewer` | `.ts` `.tsx` `.mts` `.cts` `.js` `.jsx` `.mjs` `.cjs` のロジックの変更 | 型安全性・非同期・JS/TS イディオム (`any` の濫用等の一次責任はここ)          |
| `postgres-reviewer`   | SQL、マイグレーション、ORM のクエリやスキーマ、DB 設計の文書の変更 | Postgres 設計・クエリ・インデックス・RLS・接続管理 (生 SQL / ORM DML / Markdown DB 仕様) |
| `terraform-reviewer`  | Terraform に関わる変更。`.tf` `.tfvars` `.hcl` に限らず、Terraform に渡す値を作るスクリプトや設定、Terraform の出力を実行時に使うworkflow・CLIも含む | Terraform: module と state の境界・backend・環境の取り違え・保護の喪失、可変の中継入力から最終AWS API引数までの環境境界、AWS の構成 (principle-terraform / principle-aws-architecture に準拠) |
| `ponytail-reviewer`   | 関数・抽象・依存の追加など、コードが増える変更 | 過剰設計: 不要な依存・推測的抽象・stdlib/ネイティブ機能の再実装・短縮可能なロジック (「削れるか」のみ。正しさ・セキュリティ・性能は扱わない) |
| `standard-reviewer`   | コードの変更を含む。Markdown だけの PR など、ほかのどの reviewer にも当たらない変更も、ここに 1 体回す | 役割・観点を与えない素のレビュー (他の reviewer と範囲が重なってよい) |
| `meta-reviewer`       | 新しい機能、仕組みの変更、回避策など、何を解くかの判断を含む | メタ認知: 問題設定・前提・構造 (症状対処になっていないか / 上流に軽い解はないか / そもそもやるべきか)。指摘は `scope: PR` の PR-level ブロックのみで、行単位指摘はしない |

## Phase 1: 情報収集

```bash
gh pr view <number> --json number,title,body,baseRefName,baseRefOid,headRefName,headRefOid,files
gh pr diff <number>
gh api repos/{owner}/{repo}/pulls/{number}/comments --paginate \
  --jq '[.[] | {path,line,side,body,user:.user.login}]'
gh api repos/{owner}/{repo}/pulls/{number}/reviews --paginate \
  --jq '[.[] | {state,body,user:.user.login}]'
```

PR本文を意図・範囲の判断に使い、既存指摘との重複を避ける。空差分なら終了する。コメントの不要な JSON フィールドは渡さない。

差分・参照コード・検証結果は対象の base/head SHA に揃える。差分は merge-base → head、検証結果は head と merge 結果を区別し、対応不明なら未確認とする。既存環境で対象版を検証できない場合だけ作業場所を隔離する。
統合コミットを含む積み上げPRでは、全差分を把握したうえで履歴とtreeを照合し、既存ブランチ由来の変更とPR固有の変更を切り分ける。競合解消で生じた差分はレビュー対象に残す。

## Phase 2: reviewer の選定と並列実行

PR の目的と差分から、表の条件に合い、専門的な指摘が見込める reviewer を選ぶ。一次責任が重なる場合は差分に近い 1 体に絞る。`standard-reviewer` は併用してよい。

各 reviewer を会話履歴のない新しい文脈で並列起動する。PR の目的・制約、base/head SHA、担当範囲、関連する既存指摘、[出力形式](output-format.md) の参照先を渡す。担当者は `git diff <base>...<head> -- <paths>` で担当差分を読み、必要に応じて呼び出し元も確認する。対象コミットを参照できない場合は親が同じ版の担当差分をハンクヘッダ付きで渡す。

親は全変更を担当者に割り振り、確認済みの範囲と観点を記録する。担当者が失敗しても他のレビューは続ける。未確認の範囲・観点と理由を Phase 4 で報告し、指摘ゼロでも未確認が残れば完了としない。

## Phase 3: 指摘の集約と検証

1. 指摘を `{priority,file,line,side,title,body,suggestion?,source}` に揃える。
2. 同ファイル・同根本原因の指摘を統合する (同一行、近接 ±3 行、同関数の行番号/関数名フォールバック)。同じ行でも修正が独立する問題は分ける。
3. 出典を併記し、重複説明を削る。優先度は高い方を起点に実害で調整し、修正案は単純置換できるものを優先する。
4. **独立検証**: `critical` は 1 件ずつ、他は調べるコードが同じものをまとめて、新しい読み取り専用の検証役に並列で依頼する。各検証役には目的・制約、base/head SHA、担当範囲と指摘だけを渡す。出典は伏せる。差分は Phase 2 と同じ方法で読む。検証役は head のコードと呼び出し元を調べ、各指摘に `確認` / `否定` / `判定不能` と根拠の `file:line` を返す。ローカルの HEAD が違えば `git show <head>:<path>` や `git grep <pattern> <head>` を使う。必要なら公式資料や依存のソースを参照し、ファイル変更や外部送信を伴わないテストを実行してよい。`scope: PR` は事実だけを検証し、問いや提案の当否は判定しない。
5. **最終フィルタ4テスト**を親が適用する:
   - 実害: 放置時の現実的な影響を1文で説明できるか。条件付きなら前提を示す。
   - 対応価値: 作者が直せる問題か。好みだけの指摘は除く。
   - 根拠: 手順 4 で `確認` されたか。`否定` と `判定不能` は除く。ただし `判定不能` の 🔴 は、理由を添えて観察事項に必ず残す。
   - 差分内: 本PRの変更行が修正対象か。差分外の問題は捨てず、投稿対象外の「既存の問題」に回す。

`scope: PR` の指摘は、根本原因が同じ行の指摘があればそこへ統合して出典を併記し、手段の選び方などの問いは統合先の本文に残す。残った `scope: PR` の指摘は同じ根本原因のものだけ統合し、差分内のテストを適用しない。根拠のテストで事実の一部が `否定` されたら、`確認` された事実だけで本文を書き直す。行に紐付かないためインライン投稿しない。フィルタで除外した指摘は、判断に必要なものだけ理由を添えて観察事項に残す。指摘ゼロでもよい。

## Phase 4: 統合サマリーの提示

変更の目的を短く示し、指摘を `番号 / 優先度 / 出典 / ファイル:行 / 問題と対応` の表で提示する。ゼロなら「指摘なし」。既存の問題は同じ列の別の表にする。PR全体への問い・未実施の観点・重要な観察事項があれば添える。

全ファイルの解説・コード引用・集計表は、依頼された場合か判断に必要な場合だけ出す。集計する場合、複数 reviewer の重複を合計件数で二重計上しない。

## Phase 5: Pending Review 投稿 (任意)

サマリーを見てユーザーが選んだ指摘番号 (`all` / `skip` も可) のみ投稿する。行番号未確定・PR全体の指摘と既存の問題は選択対象外と明示する。
投稿する場合だけ [posting.md](posting.md) を読み、Pending 状態に残す。submit はユーザーに委ねる。
