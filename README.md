# BDTX.Ltd News Portal

Bilingual Bangla/English news portal frontend for GitHub Pages.

## Files
- `index.html`: public news homepage
- `admin.html`: Supabase Auth-protected editorial dashboard
- `config.example.js`: copy to `config.js` and add Supabase project URL + publishable/anon key
- `supabase-schema.sql`: database schema and row-level security policies
- `favicon.svg`: BDTX brand favicon

## CMS setup
GitHub Pages remains the static host. Secure publishing requires a Supabase project (database + Auth). The Supabase publishable/anon key is intended for browser use with correctly configured Row Level Security. Never expose the service_role key.

1. Create a Supabase project.
2. Run `supabase-schema.sql` in the Supabase SQL Editor.
3. Create an editor account under Authentication.
4. Add that user's UUID to `public.admin_users` with the SQL statement at the bottom of the schema.
5. Copy `config.example.js` to `config.js`, fill in project URL and publishable/anon key, and commit `config.js` to the GitHub Pages branch. The anon/publishable key is public by design; RLS is the security boundary.
6. Open `/admin.html` and sign in.

## Deployment
Changes are prepared on branch `news-portal-v1`. Review and merge that branch into `main` to publish on the existing GitHub Pages site. Existing custom-domain DNS/CNAME settings are untouched.

## Editorial content
The homepage includes generic launch/placeholder copy until editors publish real stories. These placeholders are not reporting.
