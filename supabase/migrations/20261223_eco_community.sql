-- ECO CITY · Cộng đồng xanh: bài đăng, bình luận, thả tim.
-- Chỉ thêm mới: không sửa hay xóa dữ liệu đang có.

alter table public.eco_rows drop constraint eco_rows_col_check;
alter table public.eco_rows add constraint eco_rows_col_check check (col = any (array[
  'reports','joins','ledger','gifts','redemptions','campaigns','members','config','posts','comments','likes']));

create index if not exists eco_rows_social_uid on public.eco_rows (col, uid, updated_at) where col in ('posts','comments','likes');

-- Mọi quyền của phần cộng đồng nằm ở đây; eco_write đã xác thực người gọi trước khi chuyển sang.
create or replace function public.eco_social(p_me text, p_admin boolean, p_op text, p_col text, p_id text, p_data jsonb)
returns jsonb language plpgsql security definer set search_path to 'public' as $fn$
declare
  v_cur public.eco_rows; v_new jsonb; v_ms bigint := public.eco_now_ms(); v_text text; v_post jsonb; v_k text;
begin
  select * into v_cur from public.eco_rows where col = p_col and id = p_id and not deleted;

  if p_op = 'del' then
    if v_cur.id is null then return jsonb_build_object('ok', true, 'data', null); end if;
    if v_cur.uid <> p_me and not (p_admin and p_col <> 'likes') then raise exception 'forbidden'; end if;
    -- xóa luôn nội dung, không chỉ đánh dấu
    update public.eco_rows set deleted = true, data = '{}'::jsonb, updated_at = now() where col = p_col and id = p_id;
    if p_col = 'posts' then
      update public.eco_rows set deleted = true, data = '{}'::jsonb, updated_at = now()
       where col in ('comments','likes') and not deleted and data->>'post' = p_id;
    end if;
    return jsonb_build_object('ok', true, 'data', null);
  end if;

  if p_op = 'patch' then
    -- chỉ quản trị viên, và chỉ đổi trạng thái duyệt
    if p_col <> 'posts' or not p_admin then raise exception 'forbidden'; end if;
    if v_cur.id is null then raise exception 'not_found'; end if;
    if coalesce(p_data->>'status','') not in ('pending','approved','rejected') then raise exception 'forbidden'; end if;
    v_new := v_cur.data || jsonb_build_object('status', p_data->>'status', 'upd', v_ms);
  else
    if v_cur.id is not null then raise exception 'forbidden'; end if;
    perform pg_advisory_xact_lock(hashtext('social:' || p_me));
    v_text := btrim(coalesce(p_data->>'text',''));
    if p_col = 'posts' then
      if char_length(v_text) not between 5 and 1000 then raise exception 'bad_text'; end if;
      if not p_admin and (select count(*) from public.eco_rows where col = 'posts' and uid = p_me and updated_at > now() - interval '1 day') >= 10 then raise exception 'too_many'; end if;
      v_new := jsonb_build_object('uid', p_me, 'text', v_text, 'ts', v_ms, 'upd', v_ms,
        'status', case when p_admin then 'approved' else 'pending' end);
      foreach v_k in array array['p1','p2'] loop
        if coalesce(p_data->>v_k,'') <> '' then
          if (p_data->>v_k) !~ '^sp:[A-Za-z0-9_./-]{3,200}$' or left(p_data->>v_k, char_length(p_me) + 4) <> 'sp:' || p_me || '/' then raise exception 'bad_photo'; end if;
          v_new := v_new || jsonb_build_object(v_k, p_data->>v_k);
        end if;
      end loop;
    else
      select data into v_post from public.eco_rows where col = 'posts' and id = p_data->>'post' and not deleted;
      if coalesce(v_post->>'status','') <> 'approved' then raise exception 'no_post'; end if;
      v_new := jsonb_build_object('uid', p_me, 'post', p_data->>'post', 'ts', v_ms);
      if p_col = 'comments' then
        if char_length(v_text) not between 1 and 500 then raise exception 'bad_text'; end if;
        if (select count(*) from public.eco_rows where col = 'comments' and uid = p_me and updated_at > now() - interval '1 minute') >= 10 then raise exception 'too_many'; end if;
        v_new := v_new || jsonb_build_object('text', v_text);
      elsif p_id <> 'l_' || (p_data->>'post') || '_' || p_me then
        raise exception 'bad_id'; -- mỗi người chỉ một tim cho mỗi bài
      end if;
    end if;
  end if;

  insert into public.eco_rows(col, id, uid, data, updated_at, deleted) values (p_col, p_id, v_new->>'uid', v_new, now(), false)
  on conflict (col, id) do update set data = excluded.data, uid = excluded.uid, updated_at = now(), deleted = false;
  return jsonb_build_object('ok', true, 'data', v_new);
end $fn$;

revoke all on function public.eco_social(text, boolean, text, text, text, jsonb) from public, anon, authenticated;

-- Gắn vào eco_write ngay sau bước kiểm tra phiên, khóa tài khoản và mã; phần còn lại giữ nguyên.
do $do$
declare v_def text; v_anchor text := $a$then raise exception 'bad_id'; end if;$a$;
begin
  v_def := pg_get_functiondef('public.eco_write(text,text,text,text,jsonb)'::regprocedure);
  if position('eco_social' in v_def) > 0 then return; end if;
  if (length(v_def) - length(replace(v_def, v_anchor, ''))) / length(v_anchor) <> 1 then raise exception 'eco_write khác dự kiến — dừng lại'; end if;
  execute replace(v_def, v_anchor, v_anchor || $b$
  if p_col in ('posts','comments','likes') then return public.eco_social(v_me, v_admin, p_op, p_col, p_id, p_data); end if;$b$);
end $do$;
