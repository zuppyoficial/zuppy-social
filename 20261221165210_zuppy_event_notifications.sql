-- Add event-driven notifications while preserving existing data, tables and RLS.
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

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
create or replace function private.notify_new_like()
returns trigger language plpgsql security definer set search_path = pg_catalog as $fn$
declare post_owner uuid;
begin
  select p.author_id into post_owner from public.posts p where p.id = new.post_id;
  if post_owner is not null and post_owner <> new.user_id then
    insert into public.notifications (recipient_id, actor_id, kind, resource_id)
    values (post_owner, new.user_id, 'like', new.post_id);
  end if;
  return new;
end;
$fn$;
create or replace function private.notify_new_comment()
returns trigger language plpgsql security definer set search_path = pg_catalog as $fn$
declare post_owner uuid;
begin
  select p.author_id into post_owner from public.posts p where p.id = new.post_id;
  if post_owner is not null and post_owner <> new.author_id then
    insert into public.notifications (recipient_id, actor_id, kind, resource_id)
    values (post_owner, new.author_id, 'comment', new.post_id);
  end if;
  return new;
end;
$fn$;
revoke all on function private.notify_new_follow() from public, anon, authenticated;
revoke all on function private.notify_new_like() from public, anon, authenticated;
revoke all on function private.notify_new_comment() from public, anon, authenticated;
create trigger zuppy_notify_new_follow after insert on public.follows for each row execute function private.notify_new_follow();
create trigger zuppy_notify_new_like after insert on public.likes for each row execute function private.notify_new_like();
create trigger zuppy_notify_new_comment after insert on public.comments for each row execute function private.notify_new_comment();
