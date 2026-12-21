-- Return real follower/following profile rows only where profile visibility permits.
create or replace function public.get_profile_connections(target_id uuid, direction text)
returns table(id uuid, username text, full_name text, avatar_path text, verified_at timestamptz)
language sql stable security definer set search_path = '' as $fn$
  select p.id, p.username, p.full_name, p.avatar_path, p.verified_at
  from public.follows f
  join public.profiles p on p.id = case when direction = 'followers' then f.follower_id else f.following_id end
  where direction in ('followers','following')
    and public.can_view_profile(target_id)
    and (case when direction = 'followers' then f.following_id else f.follower_id end) = target_id
    and f.status = 'accepted'
    and public.can_view_profile(p.id)
  order by p.username;
$fn$;
revoke all on function public.get_profile_connections(uuid,text) from public, anon;
grant execute on function public.get_profile_connections(uuid,text) to authenticated;
