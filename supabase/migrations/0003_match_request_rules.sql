-- Rules for match_requests that the app alone can't guarantee.

-- One waiting request per user and sport
create unique index match_requests_one_waiting
  on match_requests (user_id, sport)
  where status = 'waiting';

-- play_date/start_time are Thai local time. Before each insert:
--   * refuse a start time that has already passed
--   * expire the user's old waiting requests, so a request nobody matched
--     doesn't block new ones through the index above
create function check_match_request() returns trigger
language plpgsql set search_path = public as $$
declare
  now_th timestamp := now() at time zone 'Asia/Bangkok';
begin
  if new.play_date + new.start_time <= now_th then
    raise exception 'start time has passed' using errcode = 'check_violation';
  end if;

  update match_requests
     set status = 'expired'
   where user_id = new.user_id
     and status = 'waiting'
     and play_date + start_time <= now_th;

  return new;
end $$;

create trigger before_match_request_insert
  before insert on match_requests
  for each row execute function check_match_request();
