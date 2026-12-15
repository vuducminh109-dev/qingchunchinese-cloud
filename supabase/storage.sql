-- Kho sách riêng tư: chỉ người được cấp quyền (hoặc quản trị) mới tải được file sách.
-- Dán vào Supabase > SQL Editor > Run.
insert into storage.buckets (id, name, public, file_size_limit) values ('books','books',false,52428800)
on conflict (id) do update set public = false, file_size_limit = 52428800;

drop policy if exists books_read on storage.objects;
create policy books_read on storage.objects for select to authenticated
  using (bucket_id = 'books' and public.can_read_book(split_part(name,'.',1)));
drop policy if exists books_admin_ins on storage.objects;
create policy books_admin_ins on storage.objects for insert to authenticated
  with check (bucket_id = 'books' and public.is_admin());
drop policy if exists books_admin_upd on storage.objects;
create policy books_admin_upd on storage.objects for update to authenticated
  using (bucket_id = 'books' and public.is_admin());
drop policy if exists books_admin_del on storage.objects;
create policy books_admin_del on storage.objects for delete to authenticated
  using (bucket_id = 'books' and public.is_admin());

-- Trỏ 5 quyển vào kho riêng (tên file: hsk1.html, hsk2.html, hsk3.html, hsk4a.html, hsk4b.html)
insert into public.book_urls (id, url) values
 ('hsk1','storage:hsk1.html'),('hsk2','storage:hsk2.html'),('hsk3','storage:hsk3.html'),
 ('hsk4a','storage:hsk4a.html'),('hsk4b','storage:hsk4b.html')
on conflict (id) do update set url = excluded.url;
