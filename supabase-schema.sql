-- Run this in your Supabase project's SQL editor.
-- It creates every table the app's services expect, plus row-level
-- security so users can only read/write their own data (admins can
-- read everything).

create extension if not exists "uuid-ossp";

-- profiles ------------------------------------------------------------
create table profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  role text default 'user' check (role in ('user', 'admin')),
  age int,
  height_cm numeric,
  weight_kg numeric,
  avatar_url text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- goals -----------------------------------------------------------------
create table goals (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  type text,
  title text not null,
  progress int default 0,
  target_date date,
  created_at timestamptz default now()
);

-- diet plans + meals ------------------------------------------------------
create table diet_plans (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  title text default 'My diet plan',
  created_at timestamptz default now()
);

create table meals (
  id uuid primary key default uuid_generate_v4(),
  diet_plan_id uuid references diet_plans(id) on delete cascade,
  name text not null,
  time_of_day text,
  calories int default 0,
  created_at timestamptz default now()
);

-- workout plans + exercises ------------------------------------------------
create table workout_plans (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  title text default 'My workout plan',
  created_at timestamptz default now()
);

create table exercises (
  id uuid primary key default uuid_generate_v4(),
  workout_plan_id uuid references workout_plans(id) on delete cascade,
  name text not null,
  sets int,
  reps int,
  created_at timestamptz default now()
);

create table workout_logs (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  exercise_id uuid references exercises(id) on delete cascade,
  completed_at timestamptz default now()
);

-- habits ------------------------------------------------------------------
create table habits (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  name text not null,
  created_at timestamptz default now()
);

create table habit_logs (
  id uuid primary key default uuid_generate_v4(),
  habit_id uuid references habits(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade,
  date date not null,
  done boolean default true,
  unique (habit_id, date)
);

-- progress logs -------------------------------------------------------------
create table progress_logs (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  weight_kg numeric,
  logged_at timestamptz default now()
);

-- body images ---------------------------------------------------------------
create table body_images (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references profiles(id) on delete cascade,
  path text not null,
  url text not null,
  created_at timestamptz default now()
);

-- storage bucket for body images (run once) ----------------------------------
insert into storage.buckets (id, name, public) values ('body-images', 'body-images', true)
on conflict do nothing;

-- row level security ----------------------------------------------------------
alter table profiles enable row level security;
alter table goals enable row level security;
alter table diet_plans enable row level security;
alter table meals enable row level security;
alter table workout_plans enable row level security;
alter table exercises enable row level security;
alter table workout_logs enable row level security;
alter table habits enable row level security;
alter table habit_logs enable row level security;
alter table progress_logs enable row level security;
alter table body_images enable row level security;

-- profiles: users read/update their own row, admins read all
create policy "profiles_select_own_or_admin" on profiles for select
  using (auth.uid() = id or exists (select 1 from profiles p where p.id = auth.uid() and p.role = 'admin'));
create policy "profiles_update_own" on profiles for update using (auth.uid() = id);
create policy "profiles_insert_own" on profiles for insert with check (auth.uid() = id);

-- simple per-table policy generator pattern: owner-only access
create policy "goals_owner" on goals for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "diet_plans_owner" on diet_plans for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "meals_owner" on meals for all using (
  exists (select 1 from diet_plans dp where dp.id = meals.diet_plan_id and dp.user_id = auth.uid())
);
create policy "workout_plans_owner" on workout_plans for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "exercises_owner" on exercises for all using (
  exists (select 1 from workout_plans wp where wp.id = exercises.workout_plan_id and wp.user_id = auth.uid())
);
create policy "workout_logs_owner" on workout_logs for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "habits_owner" on habits for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "habit_logs_owner" on habit_logs for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "progress_logs_owner" on progress_logs for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
create policy "body_images_owner" on body_images for all using (auth.uid() = user_id) with check (auth.uid() = user_id);
