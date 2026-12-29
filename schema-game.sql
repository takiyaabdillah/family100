-- ============================================================
-- Gensora — schema game & akun (tahap 2)
-- Jalankan di Supabase Dashboard -> SQL Editor -> Run.
-- Idempotent: aman dijalankan ulang. Babak 5 ditahan (belum dimainkan).
-- ============================================================

-- ---------- Perbaikan izin tabel v1 (schema.sql) ----------
-- Tanpa GRANT ini query anon kena 401 permission denied.
grant select, insert, update, delete on public.groups         to anon, authenticated;
grant select, insert, update, delete on public.rundown        to anon, authenticated;
grant select, insert, update, delete on public.anon_messages  to anon, authenticated;
grant select, insert, update, delete on public.kesan          to anon, authenticated;
grant select, insert, update, delete on public.instans        to anon, authenticated;
grant select, insert, update, delete on public.app_settings   to anon, authenticated;

-- Bucket foto (dari schema.sql, dipastikan ada + policy-nya)
insert into storage.buckets (id, name, public)
values ('instan', 'instan', true)
on conflict (id) do nothing;

drop policy if exists "instan_public_read" on storage.objects;
create policy "instan_public_read" on storage.objects
  for select using (bucket_id = 'instan');
drop policy if exists "instan_public_insert" on storage.objects;
create policy "instan_public_insert" on storage.objects
  for insert with check (bucket_id = 'instan');
drop policy if exists "instan_public_update" on storage.objects;
create policy "instan_public_update" on storage.objects
  for update using (bucket_id = 'instan') with check (bucket_id = 'instan');
drop policy if exists "instan_public_delete" on storage.objects;
create policy "instan_public_delete" on storage.objects
  for delete using (bucket_id = 'instan');

-- ---------- Akun aplikasi (admin / proyektor / peserta) ----------
-- Password diverifikasi client sebagai SHA-256(salt + ":" + password).

create table if not exists public.app_accounts (
  id           uuid primary key default gen_random_uuid(),
  username     text not null unique,
  display_name text not null default '',
  role         text not null check (role in ('admin', 'proyektor', 'peserta')),
  salt         text not null,
  pass_hash    text not null,
  created_at   timestamptz not null default now()
);

insert into public.app_accounts (username, display_name, role, salt, pass_hash) values
  ('admin',     'Admin',     'admin',     'gensora-admin', '0f483ed0059572d69826cd45b198e0fd24251f967e5219a8252e63efe62ceafc'),
  ('proyektor', 'Proyektor', 'proyektor', 'gensora-proyektor', '6928b84b1031aeb77aae9432492dea0b1438345df08ad6b300cbeb9b84227d45'),
  ('peserta',   'Peserta',   'peserta',   'gensora-peserta', '412779fc43d4342f1b2159e7f6b6b79704ea9d2840aa5a9fea449029fe615faa')
on conflict (username) do nothing;

-- ---------- Bank soal per babak ----------
-- answers: jsonb berisi daftar jawaban (text + points) per soal
-- Diisi frontend dari bank-soal.json saat pertama tersambung bila kosong.
-- Babak 5 disiapkan di data (bank-soal.json) tapi belum dimainkan.

create table if not exists public.game_questions (
  id         uuid primary key default gen_random_uuid(),
  babak      int not null check (babak between 1 and 5),
  question   text not null,
  answers    jsonb not null default '[]',
  sort       int not null default 0,
  created_at timestamptz not null default now()
);

-- ---------- Tim peserta acara (10 kelompok) ----------

create table if not exists public.game_teams (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  sort       int not null default 0,
  created_at timestamptz not null default now()
);

insert into public.game_teams (name, sort)
select v.name, v.sort
from (values
  ('Grup 1', 0),
  ('Grup 2', 1),
  ('Grup 3', 2),
  ('Grup 4', 3),
  ('Grup 5', 4),
  ('Grup 6', 5),
  ('Grup 7', 6),
  ('Grup 8', 7),
  ('Grup 9', 8),
  ('Grup 10', 9)
) as v(name, sort)
where not exists (select 1 from public.game_teams);

-- ---------- State permainan bersama (layar proyektor) ----------

create table if not exists public.game_state (
  id            int primary key check (id = 1),
  babak         int not null default 1,
  question_text text not null default '',
  revealed      jsonb not null default '[]',
  scores        jsonb not null default '{}',
  phase         text not null default 'idle',
  updated_at    timestamptz not null default now()
);

insert into public.game_state (id) values (1)
on conflict (id) do nothing;

-- ---------- Index ----------

create index if not exists game_questions_babak_idx on public.game_questions (babak, sort);
create index if not exists game_teams_sort_idx on public.game_teams (sort, created_at);

-- ---------- RLS + GRANT ----------

alter table public.app_accounts  enable row level security;
alter table public.game_questions enable row level security;
alter table public.game_teams    enable row level security;
alter table public.game_state    enable row level security;

drop policy if exists "gensora_public_all" on public.app_accounts;
create policy "gensora_public_all" on public.app_accounts
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.game_questions;
create policy "gensora_public_all" on public.game_questions
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.game_teams;
create policy "gensora_public_all" on public.game_teams
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.game_state;
create policy "gensora_public_all" on public.game_state
  for all using (true) with check (true);

grant select, insert, update, delete on public.app_accounts   to anon, authenticated;
grant select, insert, update, delete on public.game_questions to anon, authenticated;
grant select, insert, update, delete on public.game_teams     to anon, authenticated;
grant select, insert, update, delete on public.game_state     to anon, authenticated;

-- ---------- Riwayat permainan per babak selesai ----------
create table if not exists public.game_history (
  id         uuid primary key default gen_random_uuid(),
  babak      int not null,
  scores     jsonb not null default '{}',
  standings  jsonb not null default '[]',
  created_at timestamptz not null default now()
);
create index if not exists game_history_created_idx on public.game_history (created_at desc);
alter table public.game_history enable row level security;
drop policy if exists "gensora_public_all" on public.game_history;
create policy "gensora_public_all" on public.game_history
  for all using (true) with check (true);
grant select, insert, update, delete on public.game_history to anon, authenticated;
