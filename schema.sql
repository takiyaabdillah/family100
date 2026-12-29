-- ============================================================
-- Gensora — skema database Supabase
-- Jalankan SEKALI di Supabase Dashboard → SQL Editor → New query → Run.
-- Skrip ini idempotent (aman dijalankan ulang).
-- ============================================================

-- ---------- Tabel ----------

create table if not exists public.groups (
  id         uuid primary key default gen_random_uuid(),
  name       text not null,
  blue       int[] not null default '{}',
  pink       int[] not null default '{}',
  sort       int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.rundown (
  id         uuid primary key default gen_random_uuid(),
  time       text not null,
  title      text not null,
  description text not null default '',
  created_at timestamptz not null default now()
);

create table if not exists public.anon_messages (
  id         uuid primary key default gen_random_uuid(),
  text       text not null,
  likes      int not null default 0,
  created_at timestamptz not null default now()
);

create table if not exists public.kesan (
  id         uuid primary key default gen_random_uuid(),
  name       text,
  text       text not null,
  rating     int not null default 0 check (rating between 0 and 5),
  fav        boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists public.instans (
  id         uuid primary key default gen_random_uuid(),
  url        text,
  image_data text,
  created_at timestamptz not null default now()
);

create table if not exists public.app_settings (
  id          int primary key check (id = 1),
  show_info   boolean not null default true,
  show_rundown boolean not null default true,
  show_anon   boolean not null default true,
  show_kesan  boolean not null default true
);

insert into public.app_settings (id)
values (1)
on conflict (id) do nothing;

-- ---------- Index (urutan tampil terbaru / jadwal) ----------

create index if not exists groups_sort_idx
  on public.groups (sort, created_at);
create index if not exists rundown_time_idx
  on public.rundown (time);
create index if not exists anon_messages_created_idx
  on public.anon_messages (created_at desc);
create index if not exists kesan_created_idx
  on public.kesan (created_at desc);
create index if not exists instans_created_idx
  on public.instans (created_at desc);

-- ---------- Row Level Security ----------
-- Papan acara publik: pemegang publishable key boleh baca/tulis.
-- (Mode Admin/Peserta di aplikasi bersifat lokal per perangkat;
--  perlindungan per-akun butuh Supabase Auth — tahap terpisah.)

alter table public.groups         enable row level security;
alter table public.rundown        enable row level security;
alter table public.anon_messages  enable row level security;
alter table public.kesan          enable row level security;
alter table public.instans        enable row level security;
alter table public.app_settings   enable row level security;

drop policy if exists "gensora_public_all" on public.groups;
create policy "gensora_public_all" on public.groups
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.rundown;
create policy "gensora_public_all" on public.rundown
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.anon_messages;
create policy "gensora_public_all" on public.anon_messages
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.kesan;
create policy "gensora_public_all" on public.kesan
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.instans;
create policy "gensora_public_all" on public.instans
  for all using (true) with check (true);

drop policy if exists "gensora_public_all" on public.app_settings;
create policy "gensora_public_all" on public.app_settings
  for all using (true) with check (true);

-- ---------- Storage: bucket foto Instan ----------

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
