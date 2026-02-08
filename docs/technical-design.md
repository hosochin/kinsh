# 技術設計書 - 禁酒トラッカー (kinsh)

## 概要

禁酒の継続日数を記録・可視化し、モチベーションを維持するためのWebアプリケーション。

## 技術スタック

| カテゴリ | 技術 |
|---------|------|
| フレームワーク | Next.js 15 (App Router) |
| 言語 | TypeScript |
| スタイリング | Tailwind CSS v4 |
| UIコンポーネント | shadcn/ui (New York) |
| バックエンド/DB | Supabase (PostgreSQL, Auth) |
| ホスティング | Vercel |
| パッケージマネージャ | pnpm |

## ディレクトリ構成

```
src/
├── app/              # Next.js App Router (ページ・レイアウト)
├── components/       # 共通コンポーネント
│   └── ui/           # shadcn/ui コンポーネント
├── lib/              # ユーティリティ・外部サービス
│   ├── utils.ts      # 汎用ユーティリティ (shadcn/ui)
│   └── supabase/     # Supabase クライアント設定
└── types/            # 型定義
```

## フェーズ計画

### Phase 1: 基盤構築
- Next.js プロジェクト初期化
- Supabase プロジェクト作成・接続
- 認証機能 (Supabase Auth)

### Phase 2: コア機能
- 禁酒開始日の記録
- 継続日数の計算・表示
- カレンダー表示

### Phase 3: モチベーション機能
- 実績・バッジシステム
- 統計ダッシュボード
- リマインダー通知

## データモデル (予定)

### users テーブル
Supabase Auth で管理。

### sobriety_records テーブル
| カラム | 型 | 説明 |
|--------|------|------|
| id | uuid | 主キー |
| user_id | uuid | ユーザーID (FK) |
| start_date | date | 禁酒開始日 |
| end_date | date | 終了日 (null = 継続中) |
| created_at | timestamptz | 作成日時 |

## 認証

Supabase Auth を使用。以下の認証方法をサポート予定:
- メール/パスワード
- Google OAuth (将来)

## デプロイ

- Vercel にデプロイ
- GitHub 連携による自動デプロイ
- 環境変数は Vercel のダッシュボードで管理
