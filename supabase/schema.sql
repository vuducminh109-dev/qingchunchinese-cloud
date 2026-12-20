-- qingchunchinese.cloud: bảng, quyền (RLS) và dữ liệu mẫu cho Supabase.
-- Dán toàn bộ file này vào Supabase > SQL Editor > Run. Chạy lại nhiều lần vẫn an toàn.

create table if not exists public.admins   (user_id uuid primary key references auth.users on delete cascade);
create table if not exists public.profiles (id uuid primary key references auth.users on delete cascade, email text, name text, created_at timestamptz default now());
create table if not exists public.library  (id text primary key, data jsonb not null default '{}');
create table if not exists public.book_urls(id text primary key, url text not null);
create table if not exists public.config   (id text primary key, data jsonb not null default '{}');
create table if not exists public.grants   (id text primary key, data jsonb not null default '{}', updated_at timestamptz default now());
create table if not exists public.requests (id text primary key, data jsonb not null default '{}', updated_at timestamptz default now());

create or replace function public.is_admin() returns boolean
language sql security definer set search_path = public stable
as $$ select exists (select 1 from public.admins where user_id = auth.uid()) $$;

-- Người được mở cuốn này chưa (miễn phí, được cấp còn hạn, hoặc là admin)
create or replace function public.can_read_book(book text) returns boolean
language sql security definer set search_path = public stable
as $$
  select public.is_admin()
  or exists (select 1 from public.library l where l.id = book and coalesce((l.data->>'free')::boolean, false))
  or exists (
    select 1 from public.grants g
    where g.id = auth.uid()::text
      and g.data->'books'->book is not null
      and (coalesce(g.data->'books'->book->>'until','') = ''
           or (g.data->'books'->book->>'until') >= to_char(now() at time zone 'Asia/Ho_Chi_Minh','YYYY-MM-DD'))
  )
$$;

create or replace function public.handle_new_user() returns trigger
language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, email, name)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', split_part(new.email,'@',1)))
  on conflict (id) do nothing;
  return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.handle_new_user();
-- tài khoản đã có trước khi chạy file này
insert into public.profiles (id, email, name)
select id, email, coalesce(raw_user_meta_data->>'full_name', raw_user_meta_data->>'name', split_part(email,'@',1)) from auth.users
on conflict (id) do nothing;

alter table public.admins    enable row level security;
alter table public.profiles  enable row level security;
alter table public.library   enable row level security;
alter table public.book_urls enable row level security;
alter table public.config    enable row level security;
alter table public.grants    enable row level security;
alter table public.requests  enable row level security;

drop policy if exists admins_self on public.admins;
create policy admins_self on public.admins for select to authenticated using (user_id = auth.uid());

drop policy if exists profiles_read on public.profiles;
create policy profiles_read on public.profiles for select to authenticated using (id = auth.uid() or public.is_admin());

drop policy if exists library_read on public.library;
create policy library_read on public.library for select to authenticated using (true);
drop policy if exists library_write on public.library;
create policy library_write on public.library for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists urls_read on public.book_urls;
create policy urls_read on public.book_urls for select to authenticated using (public.can_read_book(id));
drop policy if exists urls_write on public.book_urls;
create policy urls_write on public.book_urls for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists config_read on public.config;
create policy config_read on public.config for select to authenticated using (true);
drop policy if exists config_write on public.config;
create policy config_write on public.config for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists grants_read on public.grants;
create policy grants_read on public.grants for select to authenticated using (id = auth.uid()::text or public.is_admin());
drop policy if exists grants_write on public.grants;
create policy grants_write on public.grants for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists req_read on public.requests;
create policy req_read on public.requests for select to authenticated using (id = auth.uid()::text or public.is_admin());
drop policy if exists req_insert on public.requests;
create policy req_insert on public.requests for insert to authenticated with check (id = auth.uid()::text or public.is_admin());
drop policy if exists req_update on public.requests;
create policy req_update on public.requests for update to authenticated using (id = auth.uid()::text or public.is_admin()) with check (id = auth.uid()::text or public.is_admin());
drop policy if exists req_delete on public.requests;
create policy req_delete on public.requests for delete to authenticated using (id = auth.uid()::text or public.is_admin());

-- Dữ liệu mẫu (chỉ chèn nếu chưa có)
insert into public.library (id, data) values
 ('hsk1',  '{"lv":1,"free":false,"amount":199000,"price":"199.000đ"}'),
 ('hsk2',  '{"lv":2,"free":false,"amount":249000,"price":"249.000đ"}'),
 ('hsk3',  '{"lv":3,"free":false,"amount":299000,"price":"299.000đ"}'),
 ('hsk4a', '{"lv":4,"free":false,"amount":249000,"price":"249.000đ"}'),
 ('hsk4b', '{"lv":4,"free":false,"amount":249000,"price":"249.000đ"}'),
 ('hsk5',  '{"lv":5,"free":true,"amount":0,"price":""}')
on conflict (id) do nothing;
insert into public.book_urls (id, url) values
 ('hsk1',  'https://claude.ai/artifact/3PYiaGGYWU5hBC56RS7e8R'),
 ('hsk2',  'https://claude.ai/artifact/L6xefVhkmbKURzgUuxUNTm'),
 ('hsk3',  'https://claude.ai/artifact/BoFuTXHeZXWFRWpFnqCs6F'),
 ('hsk4a', 'https://claude.ai/artifact/5hyLwQDjCM1QYRyen51ith'),
 ('hsk4b', 'https://claude.ai/artifact/5hyLwQDjCM1QYRyen51ith'),
 ('hsk5',  'https://claude.ai/artifact/5B3ybxSAUmg5cLxDv36s3M')
on conflict (id) do nothing;
insert into public.config (id, data) values
 ('site', '{"payInfo":"Chuyển khoản đúng số tiền và đúng nội dung bên dưới, rồi bấm gửi yêu cầu. Quản trị viên xác nhận xong sẽ mở sách cho tài khoản của bạn.","bank":{"name":"Techcombank","bin":"970407","acc":"","holder":"VU DUC MINH"}}')
on conflict (id) do nothing;

-- BƯỚC CUỐI: đặt tài khoản quản trị. Đăng nhập web một lần, rồi chạy dòng dưới
-- (thay email bằng email bạn dùng để đăng nhập):
-- insert into public.admins (user_id) select id from auth.users where email = 'email-cua-ban@gmail.com' on conflict do nothing;
