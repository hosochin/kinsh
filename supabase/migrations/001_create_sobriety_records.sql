-- Create sobriety_records table
create table sobriety_records (
  id uuid default gen_random_uuid() primary key,
  user_id uuid references auth.users(id) on delete cascade not null,
  start_date date not null,
  end_date date default null,
  created_at timestamptz default now() not null
);

-- Enable RLS
alter table sobriety_records enable row level security;

-- RLS policies: users can only access their own records
create policy "Users can view own records" on sobriety_records
  for select using (auth.uid() = user_id);

create policy "Users can insert own records" on sobriety_records
  for insert with check (auth.uid() = user_id);

create policy "Users can update own records" on sobriety_records
  for update using (auth.uid() = user_id);

create policy "Users can delete own records" on sobriety_records
  for delete using (auth.uid() = user_id);

-- Index for faster lookups by user
create index sobriety_records_user_id_idx on sobriety_records(user_id);
