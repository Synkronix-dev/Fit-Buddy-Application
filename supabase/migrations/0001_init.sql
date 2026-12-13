-- FitBuddy initial schema (MVP)
-- Run in Supabase: Dashboard > SQL Editor, or `supabase db push`.

create type sport as enum ('badminton', 'football', 'basketball');
create type request_status as enum ('waiting', 'matched', 'cancelled', 'expired');
create type match_status as enum ('upcoming', 'finished', 'cancelled');

-- One row per user, created automatically on sign up
create table profiles (
  id uuid primary key references auth.users on delete cascade,
  display_name text not null default '',
  avatar_url text,
  fit_points int not null default 0 check (fit_points >= 0),
  created_at timestamptz not null default now()
);

-- Answers from the onboarding "question" screens
create table user_sports (
  user_id uuid references profiles on delete cascade,
  sport sport not null,
  level smallint check (level between 1 and 5),
  positions text[] not null default '{}',   -- e.g. {'ST','CM'} for football
  primary key (user_id, sport)
);

create table courts (
  id bigint generated always as identity primary key,
  name text not null,
  sport sport not null,
  address text,
  lat double precision not null,
  lng double precision not null
);

-- "please select the Field" screen: one row per press of "Match"
create table match_requests (
  id bigint generated always as identity primary key,
  user_id uuid not null references profiles on delete cascade,
  sport sport not null,
  court_id bigint references courts,          -- null = any court
  play_date date not null,
  start_time time not null,
  end_time time not null check (end_time > start_time),
  positions text[] not null default '{}',
  status request_status not null default 'waiting',
  match_id bigint,
  created_at timestamptz not null default now()
);

create table matches (
  id bigint generated always as identity primary key,
  sport sport not null,
  court_id bigint references courts,
  starts_at timestamptz not null,
  status match_status not null default 'upcoming',
  created_at timestamptz not null default now()
);

alter table match_requests
  add constraint match_requests_match_fk foreign key (match_id) references matches;

create table match_players (
  match_id bigint references matches on delete cascade,
  user_id uuid references profiles on delete cascade,
  primary key (match_id, user_id)
);

-- Chat: one conversation per match (group) or per pair of users
create table conversations (
  id bigint generated always as identity primary key,
  match_id bigint references matches on delete set null,
  created_at timestamptz not null default now()
);

create table conversation_members (
  conversation_id bigint references conversations on delete cascade,
  user_id uuid references profiles on delete cascade,
  primary key (conversation_id, user_id)
);

create table messages (
  id bigint generated always as identity primary key,
  conversation_id bigint not null references conversations on delete cascade,
  sender_id uuid not null references profiles on delete cascade,
  body text not null check (length(body) between 1 and 2000),
  created_at timestamptz not null default now()
);

-- Review a player (reviewee_id) or a court (court_id) after a match
create table reviews (
  id bigint generated always as identity primary key,
  match_id bigint not null references matches on delete cascade,
  reviewer_id uuid not null references profiles on delete cascade,
  reviewee_id uuid references profiles on delete cascade,
  court_id bigint references courts,
  rating smallint not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now(),
  check ((reviewee_id is null) <> (court_id is null)),
  check (reviewee_id is distinct from reviewer_id)
);
create unique index reviews_one_per_target
  on reviews (match_id, reviewer_id, coalesce(reviewee_id::text, court_id::text));

-- Ledger of FIT points; profiles.fit_points is the running total
create table point_transactions (
  id bigint generated always as identity primary key,
  user_id uuid not null references profiles on delete cascade,
  amount int not null,
  reason text not null,
  created_at timestamptz not null default now()
);

------------------------------------------------------------------------------
-- Triggers
------------------------------------------------------------------------------

create function handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into profiles (id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''));
  return new;
end $$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user();

-- +10 FIT points for each review written
create function award_review_points() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into point_transactions (user_id, amount, reason)
  values (new.reviewer_id, 10, 'review');
  update profiles set fit_points = fit_points + 10 where id = new.reviewer_id;
  return new;
end $$;

create trigger on_review_created
  after insert on reviews
  for each row execute function award_review_points();

------------------------------------------------------------------------------
-- Row Level Security: users only touch their own data
------------------------------------------------------------------------------

alter table profiles enable row level security;
alter table user_sports enable row level security;
alter table courts enable row level security;
alter table match_requests enable row level security;
alter table matches enable row level security;
alter table match_players enable row level security;
alter table conversations enable row level security;
alter table conversation_members enable row level security;
alter table messages enable row level security;
alter table reviews enable row level security;
alter table point_transactions enable row level security;

create policy "profiles readable by signed-in users" on profiles
  for select to authenticated using (true);
-- fit_points is changed only by triggers, never by the app
create policy "update own profile" on profiles
  for update to authenticated using (id = auth.uid()) with check (id = auth.uid());
revoke update on profiles from authenticated;
grant update (display_name, avatar_url) on profiles to authenticated;

create policy "read sports" on user_sports
  for select to authenticated using (true);
create policy "manage own sports" on user_sports
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

create policy "courts readable" on courts
  for select to authenticated using (true);

create policy "own requests" on match_requests
  for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Helpers avoid recursive RLS (a policy on a table can't query that same table)
create function is_player(m bigint) returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from match_players
                 where match_id = m and user_id = auth.uid());
$$;

create function is_member(conv bigint) returns boolean
language sql security definer stable set search_path = public as $$
  select exists (select 1 from conversation_members
                 where conversation_id = conv and user_id = auth.uid());
$$;

create policy "players see their matches" on matches
  for select to authenticated using (is_player(id));
create policy "players see teammates" on match_players
  for select to authenticated using (is_player(match_id));

create policy "members see conversation" on conversations
  for select to authenticated using (is_member(id));
create policy "members see members" on conversation_members
  for select to authenticated using (is_member(conversation_id));
create policy "members read messages" on messages
  for select to authenticated using (is_member(conversation_id));
create policy "members send messages" on messages
  for insert to authenticated
  with check (sender_id = auth.uid() and is_member(conversation_id));

create policy "reviews readable" on reviews
  for select to authenticated using (true);
create policy "review matches you played" on reviews
  for insert to authenticated with check (
    reviewer_id = auth.uid()
    and is_player(match_id));

create policy "own point history" on point_transactions
  for select to authenticated using (user_id = auth.uid());

-- Realtime for waiting screen, chat and scoreboard
alter publication supabase_realtime add table match_requests, messages;

------------------------------------------------------------------------------
-- Sample courts near Thammasat Rangsit (edit to real data)
------------------------------------------------------------------------------
insert into courts (name, sport, address, lat, lng) values
  ('TU Sport Center – Badminton', 'badminton', 'Thammasat Rangsit', 14.0705, 100.6030),
  ('TU Football Field',          'football',  'Thammasat Rangsit', 14.0690, 100.6005),
  ('TU Basketball Court',        'basketball','Thammasat Rangsit', 14.0712, 100.6018);
