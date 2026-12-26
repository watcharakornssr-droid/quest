-- Quest Survival: ตารางเก็บความคืบหน้าผู้เล่น
-- วิธีใช้: Supabase Dashboard → SQL Editor → วางทั้งไฟล์นี้ → Run

create table if not exists public.game_saves (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  username   text,
  save       jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.game_saves enable row level security;

-- ผู้เล่นอ่าน/เขียนได้เฉพาะเซฟของตัวเอง
drop policy if exists "read own save" on public.game_saves;
create policy "read own save" on public.game_saves
  for select to authenticated using ((select auth.uid()) = user_id);

drop policy if exists "insert own save" on public.game_saves;
create policy "insert own save" on public.game_saves
  for insert to authenticated with check ((select auth.uid()) = user_id);

drop policy if exists "update own save" on public.game_saves;
create policy "update own save" on public.game_saves
  for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
