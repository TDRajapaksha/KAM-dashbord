create or replace function public.login_user(
  p_username text,
  p_password text
)
returns jsonb
language plpgsql
security definer
set search_path = pg_catalog, public, extensions
as $$
declare
  v_user public."usersT"%rowtype;
begin
  select *
    into v_user
    from public."usersT" as u
   where lower(u.f_name) = lower(btrim(p_username))
     and u.is_active;

  if not found
      or v_user.password is null
      or p_password is null
      or extensions.crypt(p_password, v_user.password)
           is distinct from v_user.password then
    return null;
  end if;

  return jsonb_build_object(
    'id', v_user.id,
    'f_name', v_user.f_name,
    'email', v_user.email,
    'is_admin', v_user.is_admin,
    'is_active', v_user.is_active
  );
end;
$$;

revoke all on function public.login_user(text, text) from public;
grant execute on function public.login_user(text, text) to anon, authenticated;

notify pgrst, 'reload schema';
