# Supabase セキュリティガイド

## Row Level Security (RLS)

### 概要
PostgreSQL の行レベルセキュリティ機能。テーブルの各行に対して「誰がアクセスできるか」をポリシーとして定義する。
Supabase はクライアント（ブラウザ）から直接 DB にアクセスする設計のため、全テーブルで RLS を有効にすることが必須。

### 仕組み
1. ユーザーがログインすると、Supabase Auth が JWT トークンを発行
2. クライアントからのリクエストには JWT が自動的に付与される
3. PostgreSQL 側で `auth.uid()` 関数を使うと、JWT からユーザーIDを取得できる
4. RLS ポリシーで `auth.uid()` と行の `user_id` を比較し、アクセス制御を行う

### ポリシーの例

```sql
-- 自分のデータだけ読める
create policy "Users can view own records" on sobriety_records
  for select using (auth.uid() = user_id);

-- 自分のデータだけ挿入できる（他人の user_id での INSERT を防止）
create policy "Users can insert own records" on sobriety_records
  for insert with check (auth.uid() = user_id);

-- 自分のデータだけ更新できる
create policy "Users can update own records" on sobriety_records
  for update using (auth.uid() = user_id);

-- 自分のデータだけ削除できる
create policy "Users can delete own records" on sobriety_records
  for delete using (auth.uid() = user_id);
```

### user_id の偽装は不可能
- `auth.uid()` は JWT トークンから取得される
- JWT は Supabase サーバー側で署名されており、クライアント側で改ざんは不可能
- INSERT 時のポリシーで `auth.uid() = user_id` を検証すれば、他人の user_id でのデータ作成も防げる

## API キーの種類と用途

| キー | 用途 | RLS |
|------|------|-----|
| anon key (publishable) | クライアント側で使用。公開して良い | 適用される |
| service_role key | サーバー側のみで使用。絶対にクライアントに露出させない | **バイパスする** |

### anon key
- ブラウザに公開されるキー（`NEXT_PUBLIC_SUPABASE_ANON_KEY`）
- RLS ポリシーが適用されるため、ポリシーで許可された操作のみ可能
- 公開しても安全（RLS が正しく設定されている前提）

### service_role key
- RLS を完全にバイパスする特権キー
- サーバーサイド（Server Actions, API Routes）でのみ使用
- 環境変数 `SUPABASE_SERVICE_ROLE_KEY`（`NEXT_PUBLIC_` を付けない）
- 管理者機能やバッチ処理で全データにアクセスする場合に使用

## 管理者のアクセス範囲

| 方法 | アクセス範囲 | 用途 |
|------|-------------|------|
| Supabase ダッシュボード | 全データ（RLS 迂回） | 手動でのデータ確認・管理 |
| service_role キー | 全データ（RLS バイパス） | 管理者画面・バッチ処理 |
| anon キー | RLS ポリシー通り | 通常のユーザー操作 |

## セキュリティチェックリスト

- [ ] 全テーブルで RLS を有効にしているか
- [ ] 各テーブルに適切なポリシー（SELECT / INSERT / UPDATE / DELETE）を設定しているか
- [ ] service_role キーがクライアントに露出していないか
- [ ] `NEXT_PUBLIC_` 付きの環境変数に機密情報を入れていないか
- [ ] Server Component / Server Action では `supabase.auth.getUser()` でユーザーを検証しているか（`getSession()` ではなく）
