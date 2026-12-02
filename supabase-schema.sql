-- BDTX.Ltd news CMS schema for Supabase (PostgreSQL)
create extension if not exists pgcrypto;
create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);
create table if not exists public.news_articles (
  id uuid primary key default gen_random_uuid(),
  category text not null default 'News',
  en_category text,
  title_bn text not null,
  title_en text,
  summary_bn text,
  summary_en text,
  body_bn text,
  body_en text,
  image_url text,
  status text not null default 'draft' check (status in ('draft','published')),
  author_id uuid references auth.users(id) on delete set null,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index if not exists news_articles_status_published_idx on public.news_articles(status,published_at desc);
-- SECURITY DEFINER helper avoids recursive RLS checks on admin_users.
create or replace function public.is_bdtx_admin()
returns boolean language sql stable security definer
set search_path = public
as $$ select exists(select 1 from public.admin_users where user_id = auth.uid()); $$;
revoke all on function public.is_bdtx_admin() from public;
grant execute on function public.is_bdtx_admin() to anon, authenticated;
alter table public.admin_users enable row level security;
alter table public.news_articles enable row level security;
drop policy if exists "Admins can read admin list" on public.admin_users;
create policy "Admins can read admin list" on public.admin_users for select to authenticated
using (public.is_bdtx_admin());
drop policy if exists "Public can read published news" on public.news_articles;
create policy "Public can read published news" on public.news_articles for select to anon, authenticated
using (status='published' or public.is_bdtx_admin());
drop policy if exists "Admins can insert news" on public.news_articles;
create policy "Admins can insert news" on public.news_articles for insert to authenticated
with check (public.is_bdtx_admin());
drop policy if exists "Admins can update news" on public.news_articles;
create policy "Admins can update news" on public.news_articles for update to authenticated
using (public.is_bdtx_admin()) with check (public.is_bdtx_admin());
drop policy if exists "Admins can delete news" on public.news_articles;
create policy "Admins can delete news" on public.news_articles for delete to authenticated
using (public.is_bdtx_admin());
create or replace function public.set_news_article_timestamps()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  if new.status = 'published' and (tg_op = 'INSERT' or old.status is distinct from 'published') then
    new.published_at = coalesce(new.published_at, now());
  end if;
  return new;
end; $$;
drop trigger if exists news_article_timestamps on public.news_articles;
create trigger news_article_timestamps before insert or update on public.news_articles
for each row execute function public.set_news_article_timestamps();
-- 1) Create an editor account in Supabase Authentication.
-- 2) Copy that account's UUID and run this once:
-- insert into public.admin_users(user_id) values ('AUTH_USER_UUID_HERE');
