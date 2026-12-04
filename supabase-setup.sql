-- Emberdeep: database setup (its own tables and accounts; Otolith Isles and Starlung are untouched).
-- Paste ALL of this into Supabase > SQL Editor > New query > Run.

create table if not exists public.emb_saves (
  user_id uuid primary key references auth.users(id) on delete cascade,
  state jsonb not null,
  updated_at timestamptz not null default now()
);
alter table public.emb_saves enable row level security;
drop policy if exists "emb own read" on public.emb_saves;
drop policy if exists "emb own insert" on public.emb_saves;
drop policy if exists "emb own update" on public.emb_saves;
create policy "emb own read"   on public.emb_saves for select to authenticated using (auth.uid() = user_id);
create policy "emb own insert" on public.emb_saves for insert to authenticated with check (auth.uid() = user_id);
create policy "emb own update" on public.emb_saves for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

create table if not exists public.emb_board (
  user_id uuid primary key references auth.users(id) on delete cascade,
  name text not null check (char_length(name) between 1 and 24),
  earned integer not null default 0 check (earned >= 0 and earned < 10000000),
  lv integer not null default 1,
  mastered integer not null default 0,
  ans integer not null default 0,
  bosses integer not null default 0,
  eq jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.emb_board enable row level security;
drop policy if exists "emb board read" on public.emb_board;
drop policy if exists "emb board insert own" on public.emb_board;
drop policy if exists "emb board update own" on public.emb_board;
create policy "emb board read"       on public.emb_board for select to anon, authenticated using (true);
create policy "emb board insert own" on public.emb_board for insert to authenticated with check (auth.uid() = user_id);
create policy "emb board update own" on public.emb_board for update to authenticated using (auth.uid() = user_id) with check (auth.uid() = user_id);

do $$ begin
  alter publication supabase_realtime add table public.emb_board;
exception when duplicate_object then null; end $$;
