-- The Master's Corner — database schema
-- Run this in Supabase SQL Editor (Project > SQL Editor > New query > paste > Run)

create extension if not exists "pgcrypto";

create table if not exists teachers (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  position text,
  subjects text,
  notes text,
  created_at timestamptz default now()
);

create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  email text unique not null,
  password_hash text not null,
  role text not null check (role in ('master','teacher')),
  teacher_id uuid references teachers(id) on delete set null,
  created_at timestamptz default now()
);

create table if not exists categories (
  id uuid primary key default gen_random_uuid(),
  text text not null,
  created_at timestamptz default now()
);

create table if not exists pmcf (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid references teachers(id) on delete cascade,
  category_id uuid references categories(id) on delete set null,
  grade text,
  section text,
  observation_date date,
  observation_time text,
  rating_period text,
  status text default 'draft' check (status in ('draft','final')),
  created_by uuid references users(id),
  created_at timestamptz default now()
);

create table if not exists pmcf_rows (
  id uuid primary key default gen_random_uuid(),
  pmcf_id uuid references pmcf(id) on delete cascade,
  row_date date,
  incident text,
  findings text,
  output text,
  impact text,
  sort_order int default 0
);

create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid references teachers(id) on delete cascade,
  sender_user_id uuid references users(id),
  sender_name text,
  body text not null,
  created_at timestamptz default now()
);

-- Seed default categories (safe to skip if already present)
insert into categories (text) values
('Apply knowledge of content within and across curriculum teaching areas. (PPST 1.1.2)'),
('Use a range of teaching strategies that enhance learner achievement in literacy and numeracy skills. (PPST 1.4.2)'),
('Manage classroom structure to engage learners, individually or in groups, in meaningful exploration, discovery and hands-on activities. (PPST 4.4.2)'),
('Monitor and evaluate learner progress and achievement using learner attainment data. (PPST 5.3.2)')
on conflict do nothing;
