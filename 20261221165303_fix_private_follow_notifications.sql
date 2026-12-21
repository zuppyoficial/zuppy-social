-- Only notify for accepted follows, including a profile owner's acceptance of a request.
create or replace function private.notify_new_follow()
returns trigger language plpgsql security definer set search_path = pg_catalog as $fn$
begin
  if new.status = 'accepted'
     and new.follower_id <> new.following_id
     and (tg_op = 'INSERT' or old.status is distinct from new.status) then
    insert into public.notifications (recipient_id, actor_id, kind, resource_id)
    values (new.following_id, new.follower_id, 'follow', null);
  end if;
  return new;
end;
$fn$;
drop trigger if exists zuppy_notify_new_follow on public.follows;
create trigger zuppy_notify_new_follow
  after insert or update of status on public.follows
  for each row execute function private.notify_new_follow();
