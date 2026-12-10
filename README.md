# Nativum 公式サイト (サンプル)

[Nativum](https://github.com/hnkNkm/nativum) (Passive Native Web UI System) の公式サイト風サンプルページです。
HTML + `nativum.css` のみで構成され、**実行時 JavaScript はゼロ** です。

## 構成

```text
public/
├── index.html                 # ランディングページ (1ページ)
├── admin.html                 # v0.3.0 dogfood 管理画面デモ (nativum.css のみ)
└── assets/
    ├── css/site.css           # トークン上書き + サイト固有スタイルのみ
    └── img/
        ├── icon-32.png        # favicon (32px)
        └── icon-64.png        # ヘッダーロゴ (32px 表示 / 2x)
flake.nix                      # nativum を flake input として参照し CSS を組み立て
serve.sh                       # ローカル確認用サーバー
.github/workflows/pages.yml    # GitHub Pages デプロイ (Nix build → upload)
```

`nativum.css` はリポジトリにコミットせず、**Nativum の git リポジトリを Nix flake input としてバージョン固定**します。現在は公式リリース Nativum v0.3.0 のタグ (`github:hnkNkm/nativum/v0.3.0`) に固定し、ビルド時に input ソースの `dist/nativum.css` を `public/` に合成します。

## 開発

ツールは flake.nix から提供します (Nix + direnv)。

```sh
nix develop              # または direnv の自動読み込み
./serve.sh               # http://localhost:8000 (ビルド成果物を配信)
nix run .#serve -- 9000  # ポート指定
```

## ビルド

```sh
nix build                # result/ にサイト一式 (nativum.css 込み) ができる
```

## Dogfood demo (v0.3.0)

`public/admin.html` は、Nativum v0.3.0 の管理画面 API を実際のページで確認する静的な dogfood デモです。`index.html` のヘッダーナビ「管理デモ」から開けます。このページは `nativum.css` のみを読み込み、**JavaScript・バックエンド・保存処理を持ちません**。`<script>`、インラインイベントハンドラ、`javascript:` URL はありません。

- `.nv-shell` — サイドバー + `main` の 2 列。狭幅では 1 列に積む。off-canvas や focus trap は使わない
- `.nv-table-scroll.nv-table-sticky` + `.nv-table-striped` — `<caption>` / `th scope` 付きの 24 行の表。既定の `max-height: 70vh` で縦スクロールし、先頭ヘッダーが sticky になる
- CRUD パターン — 一覧、`.nv-toolbar` (検索 + 操作)、`.nv-pagination`、作成・編集フォーム、notice、badge、空状態、削除確認
- ネイティブフォーム — `label` / `for`、必須・`minlength`・`pattern` による検証、`aria-invalid` + `.nv-field-error` のサーバーエラー表示例
- file input — nativum.css の `input[type="file"]::file-selector-button` が適用される
- `<search>` + `input type="search"` — 検索ランドマーク。絞り込みはせず、GET でクエリを付けて再読み込みするだけ
- `<datalist>` — オーナー入力の候補
- `<output>` — サーバーレンダリング値として固定表示 (JS では更新しない)
- `dl` / `dt` / `dd` — プロジェクト詳細
- `<dialog>` + `commandfor` — 削除確認。一覧の「削除」リンクは通常の確認セクションへ移動し、dialog は補助経路
- `nativum.print` — 印刷時にヘッダーナビ `.nv-nav`、`.nv-toolbar`、`.nv-pagination`、shell のサイドバーが非表示になり、sticky が解除され、カードと表の行がページ分割されにくくなる

デモのフォームは `method="get"` で、入力値は URL のクエリとして送信されますが保存されません。その旨をページ上に明記しています。本番の作成・編集・削除は `method="post"` + サーバー側の検証・認可・再レンダリングで実装してください。削除確認の dialog も、通常の確認ページ / POST フォームを置き換えるものではありません。

本番のフォームは次の形です (このサイトには送信先がないため、デモでは GET にしています)。

```html
<form action="/projects" method="post">
  <label for="name">プロジェクト名</label>
  <input id="name" name="name" type="text" required>
  <button class="nv-primary" type="submit">保存</button>
</form>
```

印刷はボタンではなくブラウザの印刷プレビューで確認します。`./serve.sh` または `nix run .#serve` でビルド成果物を開き、`admin.html` から印刷プレビューを表示してください。

## nativum.css の更新

新しい Nativum バージョンへ上げるときは、flake.nix の input タグを上げ、lock を更新してビルドし直します。

```sh
# flake.nix:  nativum.url = "github:hnkNkm/nativum/vX.Y.Z"; に変更
nix flake update nativum
nix build    # SHA256 は lock が保証
```

## 配信 (GitHub Pages)

`main` ブランチへの push で GitHub Actions が Nix build → Pages へ自動デプロイします。

```sh
git init
git add .
git commit -m "Nativum 公式サイト (サンプル) を追加"
gh repo create nativum-site --public --source=. --push
```

初回のみ GitHub のリポジトリ設定で **Settings → Pages → Source を "GitHub Actions"** に変更してください。

## 動作確認のポイント

- `./serve.sh` → ブラウザで `http://localhost:8000` (ダイアログ / ドロップダウン / アコーディオン / ネイティブフォーム検証を操作)
- CSS を無効化しても全コンテンツが読めること (Nativum の最重要検証)
- `nix flake check` で flake の整合確認
