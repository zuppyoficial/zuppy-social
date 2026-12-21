-- Return real profile counters only for profiles visible to the signed-in caller.
create or replace function public.get_profile_stats(target_id uuid)
returns table(posts_count bigint, followers_count bigint, following_count bigint)
language sql stable security definer set search_path = '' as $fn$
  select
    (select count(*) from public.posts p where p.author_id = target_id),
    (select count(*) from public.follows f where f.following_id = target_id and f.status = 'accepted'),
    (select count(*) from public.follows f where f.follower_id = target_id and f.status = 'accepted')
  where public.can_view_profile(target_id);
$fn$;
revoke all on function public.get_profile_stats(uuid) from public, anon;
grant execute on function public.get_profile_stats(uuid) to authenticated;
