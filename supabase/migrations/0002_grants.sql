-- Table privileges for signed-in users.
--
-- New Supabase projects no longer grant the `authenticated` role access to
-- new tables automatically, so 0001 alone gives "permission denied for
-- table ...". These grants only open the door: RLS policies in 0001 still
-- decide which rows each user can see or change.
--
-- Only what the app needs; nothing for `anon` (signed-out users).
-- Safe to run more than once.

grant usage on schema public to authenticated;

-- profiles: UPDATE (display_name, avatar_url) was already granted in 0001
grant select on profiles to authenticated;

grant select, insert, update, delete on user_sports to authenticated;

grant select on courts to authenticated;

grant select, insert, update, delete on match_requests to authenticated;

-- Matches, players and conversations are created by the matching Edge
-- Function (service role), so the app only reads them.
grant select on matches, match_players to authenticated;
grant select on conversations, conversation_members to authenticated;

grant select, insert on messages to authenticated;

grant select, insert on reviews to authenticated;

-- Points change only through the award_review_points trigger
grant select on point_transactions to authenticated;

-- Used inside the RLS policies above
grant execute on function is_player(bigint) to authenticated;
grant execute on function is_member(bigint) to authenticated;
