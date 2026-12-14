-- Private shared-workspace storage for actual Arsip file bytes.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'arsip-files',
  'arsip-files',
  false,
  26214400,
  array[
    'application/pdf',
    'text/plain',
    'text/csv',
    'application/json',
    'application/msword',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'application/vnd.ms-excel',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'image/png',
    'image/jpeg'
  ]
)
on conflict (id) do update
set public = false,
    file_size_limit = excluded.file_size_limit,
    allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists arsip_files_authenticated_read on storage.objects;
create policy arsip_files_authenticated_read
on storage.objects for select to authenticated
using (bucket_id = 'arsip-files' and (storage.foldername(name))[1] = 'shared');

drop policy if exists arsip_files_authenticated_insert on storage.objects;
create policy arsip_files_authenticated_insert
on storage.objects for insert to authenticated
with check (bucket_id = 'arsip-files' and (storage.foldername(name))[1] = 'shared');

drop policy if exists arsip_files_authenticated_update on storage.objects;
create policy arsip_files_authenticated_update
on storage.objects for update to authenticated
using (bucket_id = 'arsip-files' and (storage.foldername(name))[1] = 'shared')
with check (bucket_id = 'arsip-files' and (storage.foldername(name))[1] = 'shared');

drop policy if exists arsip_files_authenticated_delete on storage.objects;
create policy arsip_files_authenticated_delete
on storage.objects for delete to authenticated
using (bucket_id = 'arsip-files' and (storage.foldername(name))[1] = 'shared');
