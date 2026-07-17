-- ============================================================================
-- Lions Club Brigade — Supabase Database Schema (v2)
-- ============================================================================
-- Run this in Supabase → SQL Editor → New Query → Run.
-- If you already ran v1, drop the old tables first:
--   drop table if exists posts, members, meetings, club_notes cascade;
-- then run this whole file.
-- ============================================================================

-- ---------------------------------------------------------------------------
-- MEMBERS — member profiles, birthdays, and who is an admin
-- ---------------------------------------------------------------------------
create table members (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id),
  full_name text not null,
  birthday date,
  is_admin boolean default false,
  joined_at date default now()
);

alter table members enable row level security;

create policy "Logged-in members can read member list"
  on members for select
  using (auth.uid() is not null);

-- Helper function used by several policies below to check "is this
-- logged-in person an admin?" without repeating the same subquery everywhere.
create or replace function public.is_admin(uid uuid)
returns boolean as $$
  select exists (
    select 1 from members where user_id = uid and is_admin = true
  );
$$ language sql security definer stable;


-- ---------------------------------------------------------------------------
-- POSTS — the public Field Log, with an admin-approval workflow
-- status flow: 'pending' (writer submitted) -> 'published' or 'rejected'
-- ---------------------------------------------------------------------------
create table posts (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  excerpt text,
  body text not null,
  author_id uuid references auth.users(id),
  author_name text,
  status text not null default 'pending' check (status in ('pending','published','rejected')),
  submitted_at timestamptz default now(),
  published_at timestamptz,
  reviewed_by uuid references auth.users(id)
);

alter table posts enable row level security;

-- Visitors and members can read only published posts.
create policy "Public can read published posts"
  on posts for select
  using (status = 'published');

-- Writers can see their own posts regardless of status (so they can
-- track "pending" / "rejected" on their own submissions).
create policy "Writers can read their own posts"
  on posts for select
  using (auth.uid() = author_id);

-- Admins can see everything, including the pending queue.
create policy "Admins can read all posts"
  on posts for select
  using (is_admin(auth.uid()));

-- Any logged-in writer can submit a new post — but it is FORCED to start
-- as 'pending'. There is no way for a writer to publish directly.
create policy "Logged-in users can submit pending posts"
  on posts for insert
  with check (auth.uid() is not null and status = 'pending');

-- Writers can edit their own post while it's still pending (e.g. fix a typo
-- before approval) but cannot touch it once published or rejected.
create policy "Writers can edit their own pending posts"
  on posts for update
  using (auth.uid() = author_id and status = 'pending')
  with check (auth.uid() = author_id and status = 'pending');

-- Only admins can approve (-> published) or reject a post.
create policy "Admins can review posts"
  on posts for update
  using (is_admin(auth.uid()));


-- ---------------------------------------------------------------------------
-- EVENTS — meetings and community events; some public, some members-only
-- ---------------------------------------------------------------------------
create table events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  event_date timestamptz not null,
  location text,
  description text,
  is_public boolean default true
);

alter table events enable row level security;

-- Anyone can see public events (for the public Events calendar page).
create policy "Public can read public events"
  on events for select
  using (is_public = true);

-- Logged-in members can see every event, including internal ones.
create policy "Members can read all events"
  on events for select
  using (auth.uid() is not null);


-- ---------------------------------------------------------------------------
-- CLUB_NOTES — informal member-only updates
-- ---------------------------------------------------------------------------
create table club_notes (
  id uuid primary key default gen_random_uuid(),
  content text not null,
  posted_at timestamptz default now()
);

alter table club_notes enable row level security;

create policy "Logged-in members can read club notes"
  on club_notes for select
  using (auth.uid() is not null);


-- ---------------------------------------------------------------------------
-- BOARD_MEMBERS — public "Meet the Board" page
-- ---------------------------------------------------------------------------
create table board_members (
  id uuid primary key default gen_random_uuid(),
  full_name text not null,
  role_title text not null,
  bio text,
  photo_url text,
  display_order int default 0
);

alter table board_members enable row level security;

create policy "Public can read board members"
  on board_members for select
  using (true);


-- ---------------------------------------------------------------------------
-- WISDOM_QUOTES — rotating quotes shown on the homepage hero
-- ---------------------------------------------------------------------------
create table wisdom_quotes (
  id uuid primary key default gen_random_uuid(),
  quote_text text not null,
  attribution text
);

alter table wisdom_quotes enable row level security;

create policy "Public can read quotes"
  on wisdom_quotes for select
  using (true);

-- A few starter quotes so the ticker isn't empty on day one.
insert into wisdom_quotes (quote_text, attribution) values
  ('We rise by lifting others.', null),
  ('Small acts, done consistently, become a community''s character.', null),
  ('No one has ever become poor by giving.', 'Anne Frank'),
  ('The best way to find yourself is to lose yourself in the service of others.', 'Mahatma Gandhi'),
  ('A candle loses nothing by lighting another candle.', null);


-- ---------------------------------------------------------------------------
-- DONATION_PROGRESS — powers the homepage progress bar (admin-updated)
-- ---------------------------------------------------------------------------
create table donation_progress (
  id uuid primary key default gen_random_uuid(),
  goal_title text not null,
  goal_amount numeric not null,
  raised_amount numeric not null default 0,
  updated_at timestamptz default now()
);

alter table donation_progress enable row level security;

create policy "Public can read donation progress"
  on donation_progress for select
  using (true);

insert into donation_progress (goal_title, goal_amount, raised_amount) values
  ('This month: School Kits for 40 Children', 60000, 0);

-- ============================================================================
-- To make yourself an admin (so you can approve posts):
-- 1. Sign up / create your own account at write.html or members.html once
-- 2. In Supabase → Table Editor → members → find your row → set is_admin = true
-- ============================================================================
