-- ============================================================
-- SSAP & SSAP 404 포커 · 여의도 Ivy 골프존 — 쌉앤쌉 랭킹 스키마
-- Supabase Dashboard > SQL Editor 에서 그대로 실행하세요.
-- ============================================================

create table if not exists public.scores (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  nickname   text not null check (char_length(nickname) between 1 and 20),
  best_score int  not null default 0,
  best_ante  int  not null default 1,
  best_blind int  not null default 0,
  best_hand  text,
  updated_at timestamptz not null default now()
);

create index if not exists scores_leaderboard_idx
  on public.scores (best_score desc, best_ante desc);

alter table public.scores enable row level security;

-- 누구나 랭킹을 읽을 수 있음
drop policy if exists "scores_read_all" on public.scores;
create policy "scores_read_all"
  on public.scores for select
  using (true);

-- 로그인한 사용자 본인의 행만 등록/수정할 수 있음
drop policy if exists "scores_insert_own" on public.scores;
create policy "scores_insert_own"
  on public.scores for insert
  with check (auth.uid() = user_id);

drop policy if exists "scores_update_own" on public.scores;
create policy "scores_update_own"
  on public.scores for update
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

grant select on public.scores to anon, authenticated;
grant insert, update on public.scores to authenticated;
