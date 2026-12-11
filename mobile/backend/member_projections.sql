-- Apply first to a Supabase staging copy of the Swift database.
begin;

create schema if not exists ptc_mobile_private;
revoke all on schema ptc_mobile_private from public, anon, authenticated;

-- Populate only from an audited mapping of existing Auth accounts to profile IDs.
create table ptc_mobile_private.member_access (
  auth_id uuid primary key references auth.users(id) on delete cascade,
  profile_id text not null unique,
  directory_access boolean not null default false,
  birthday_access boolean not null default false
);
alter table ptc_mobile_private.member_access enable row level security;

create function public.ptc_mobile_directory()
returns table (nom text, prenom text, name text, mail text, telephone text, type text)
language sql stable security definer
set search_path = ''
as $$
  select u.nom::text, u.prenom::text, u.name::text, u.mail::text,
         u.telephone::text, u.type::text
  from public.users as u
  where u.type::text in ('normal', 'generic')
  and exists (
    select 1
    from ptc_mobile_private.member_access a
    join public.users me on me.id::text = a.profile_id
    where a.auth_id = auth.uid() and a.directory_access
  )
  order by lower(u.nom::text), lower(u.prenom::text)
$$;

create function public.ptc_mobile_birthdays_today()
returns table (prenom text, nom text, age integer)
language sql stable security definer
set search_path = ''
as $$
  select u.prenom::text, u.nom::text,
         extract(year from age(today.day, u.birthdate::date))::integer
  from public.users as u
  cross join (select (current_timestamp at time zone 'Europe/Paris')::date as day) today
  where u.type::text = 'normal'
  and extract(month from u.birthdate::date) = extract(month from today.day)
  and extract(day from u.birthdate::date) = extract(day from today.day)
  and exists (
    select 1
    from ptc_mobile_private.member_access a
    join public.users me on me.id::text = a.profile_id
    where a.auth_id = auth.uid() and a.birthday_access
  )
  order by lower(u.nom::text), lower(u.prenom::text)
$$;

revoke all on function public.ptc_mobile_directory() from public, anon, authenticated;
revoke all on function public.ptc_mobile_birthdays_today() from public, anon, authenticated;
grant execute on function public.ptc_mobile_directory() to authenticated;
grant execute on function public.ptc_mobile_birthdays_today() to authenticated;

create function public.ptc_mobile_profile()
returns table (name text, levels text)
language sql stable security definer
set search_path = ''
as $$
  select u.name::text, u.levels::text
  from ptc_mobile_private.member_access a
  join public.users u on u.id::text = a.profile_id
  where a.auth_id = auth.uid()
$$;

revoke all on function public.ptc_mobile_profile() from public, anon, authenticated;
grant execute on function public.ptc_mobile_profile() to authenticated;

create table ptc_mobile_private.report_limits (
  auth_id uuid primary key references auth.users(id) on delete cascade,
  available_at timestamptz not null
);
alter table ptc_mobile_private.report_limits enable row level security;

create function public.ptc_mobile_claim_report()
returns boolean
language plpgsql volatile security definer
set search_path = ''
as $$
begin
  if not exists (
    select 1 from ptc_mobile_private.member_access a
    join public.users u on u.id::text = a.profile_id
    where a.auth_id = auth.uid()
  ) then
    return false;
  end if;

  insert into ptc_mobile_private.report_limits as limits (auth_id, available_at)
  values (auth.uid(), now() + interval '1 minute')
  on conflict (auth_id) do update set available_at = excluded.available_at
  where limits.available_at <= now();
  return found;
end;
$$;

revoke all on function public.ptc_mobile_claim_report() from public, anon, authenticated;
grant execute on function public.ptc_mobile_claim_report() to authenticated;

commit;
