-- Payslip Tracker: run this once in Supabase → SQL Editor → New query → Run.
-- It creates the table and the private file bucket the tracker syncs to, and locks both so
-- each signed-in account can only ever see its own rows and files.
-- Everything stored here is already encrypted in the browser with your tracker passcode.

create table if not exists public.vault_items (
  user_id    uuid not null default auth.uid() references auth.users (id) on delete cascade,
  k          text not null,
  v          text not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, k)
);
create index if not exists vault_items_user_updated on public.vault_items (user_id, updated_at);

-- Every insert/update gets the server's time, which devices use to fetch only what changed
create or replace function public.vault_items_touch() returns trigger
language plpgsql set search_path = '' as $$
begin
  new.updated_at := clock_timestamp();
  return new;
end $$;
drop trigger if exists vault_items_touch on public.vault_items;
create trigger vault_items_touch before insert or update on public.vault_items
  for each row execute function public.vault_items_touch();

alter table public.vault_items enable row level security;
drop policy if exists "own rows" on public.vault_items;
create policy "own rows" on public.vault_items
  for all to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
revoke all on public.vault_items from anon;
grant select, insert, update, delete on public.vault_items to authenticated;

-- Private bucket for the encrypted PDFs, one folder per account: pdfs/<user id>/<payslip id>
insert into storage.buckets (id, name, public)
values ('pdfs', 'pdfs', false)
on conflict (id) do update set public = false;

drop policy if exists "pdfs own read"   on storage.objects;
drop policy if exists "pdfs own insert" on storage.objects;
drop policy if exists "pdfs own update" on storage.objects;
drop policy if exists "pdfs own delete" on storage.objects;
create policy "pdfs own read" on storage.objects for select to authenticated
  using (bucket_id = 'pdfs' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "pdfs own insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'pdfs' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "pdfs own update" on storage.objects for update to authenticated
  using (bucket_id = 'pdfs' and (storage.foldername(name))[1] = (select auth.uid())::text);
create policy "pdfs own delete" on storage.objects for delete to authenticated
  using (bucket_id = 'pdfs' and (storage.foldername(name))[1] = (select auth.uid())::text);
