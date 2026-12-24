# Production Inventory — Supabase setup

This repository's Supabase schema is in `supabase/schema.sql`.

## Create the backend

1. Create a Supabase project at https://supabase.com/dashboard.
2. In the project's SQL Editor, run the complete contents of `supabase/schema.sql`.
3. In Authentication -> Providers, leave Email enabled. In Authentication -> URL Configuration, set the Site URL to your deployed Vercel URL.
4. In Authentication -> Settings, turn off public sign-ups after your first account is created. Use the Supabase dashboard's Invite user flow to invite teammates.
5. Create your own user first. Then, in SQL Editor, promote your account to administrator:

```sql
update public.profiles
set role = 'admin'
where id = (select id from auth.users where email = 'YOUR_EMAIL_ADDRESS');
```

## Browser configuration

The browser app should use only the Supabase Project URL and the publishable (or legacy anon) key. These are intended for client-side use when Row Level Security is enabled. Never use the service_role key in the website, GitHub, or a browser.

The app needs these two public configuration values:
- `SUPABASE_URL` — Project URL
- `SUPABASE_ANON_KEY` — publishable/anon key

Configure them as client-visible Vercel environment variables only after the frontend integration is deployed. Do not share the service_role key.

## Data model

- `profiles`: user names and roles (admin, manager, member)
- `equipment`: shared equipment register
- `checkouts`: checkout/return history and due dates
- `activity`: audit timeline

All four tables have Row Level Security enabled. Authenticated users can read shared inventory. Only managers/admins can create or edit equipment. Members can create checkouts for themselves and return their own items; managers/admins can manage all checkouts.

## Important

This SQL establishes the secure database and permissions. It does not, by itself, convert the current static prototype to Supabase-backed operation. The frontend must be updated to authenticate users and read/write these tables before the shared system is ready for team use.
