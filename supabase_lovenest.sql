-- LoveNest: public read, pass-protected writes via RPC

-- 0) Clean old policies (safe to run even if they don't exist)
drop policy if exists "Public read lovenest" on public.lovenest_spaces;
drop policy if exists "Public insert lovenest" on public.lovenest_spaces;
drop policy if exists "Public update lovenest" on public.lovenest_spaces;

-- 1) Enable RLS and pgcrypto
alter table public.lovenest_spaces enable row level security;
create extension if not exists pgcrypto;

-- 2) Add pass hash column if missing
alter table public.lovenest_spaces
  add column if not exists pass_hash text;

-- 3) Public read policy
create policy "Anyone can read lovenest"
on public.lovenest_spaces
for select
to anon
using (true);

-- 4) RPC: update with pass check (create if not exists)
create or replace function public.update_lovenest(
  p_id   text,
  p_pass text,
  p_data jsonb
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if exists(select 1 from lovenest_spaces where id = p_id) then
    if not exists(
      select 1 from lovenest_spaces
      where id = p_id
        and (pass_hash is null or crypt(p_pass, pass_hash) = pass_hash)
    ) then
      raise exception 'invalid pass';
    end if;

    update lovenest_spaces
      set data = p_data,
          updated_at = now()
    where id = p_id;

  else
    insert into lovenest_spaces (id, data, pass_hash)
    values (
      p_id,
      p_data,
      case when coalesce(p_pass,'') = '' then null
           else crypt(p_pass, gen_salt('bf')) end
    );
  end if;
end;
$$;

-- 5) RPC: set / change pass
create or replace function public.set_lovenest_pass(
  p_id       text,
  p_old_pass text,
  p_new_pass text
) returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if not exists(select 1 from lovenest_spaces where id = p_id) then
    raise exception 'space not found';
  end if;

  if exists(select 1 from lovenest_spaces where id = p_id and pass_hash is not null) then
    if not exists(select 1 from lovenest_spaces where id = p_id and crypt(coalesce(p_old_pass,''), pass_hash) = pass_hash) then
      raise exception 'invalid pass';
    end if;
  end if;

  update lovenest_spaces
    set pass_hash = case when coalesce(p_new_pass,'') = '' then null
                         else crypt(p_new_pass, gen_salt('bf')) end,
        updated_at = now()
  where id = p_id;
end;
$$;

-- 6) Grant execute to anon
grant usage on schema public to anon;
grant execute on function public.update_lovenest(text,text,jsonb) to anon;
grant execute on function public.set_lovenest_pass(text,text,text) to anon;
