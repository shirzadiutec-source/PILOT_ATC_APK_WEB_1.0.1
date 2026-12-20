# PILOT ATC — release source 1.0.1

## Administrator portal (new)
A responsive web-based CMS is available at `/admin/` after GitHub Pages deployment. It supports:
- Supabase Auth administrator sign-in.
- Upload, list, edit and delete PDF reference documents.
- Categorize references (ICAO Annexes, ICAO Documents, Manuals, AIP, Training, etc.).
- Create, publish, edit and delete daily updates.
- Row Level Security policies so only registered administrators can modify content.

### One-time Supabase setup
1. Open the Supabase project connected to this app.
2. Open **SQL Editor → New query**.
3. Copy and run the complete script in `supabase/schema.sql`.
4. In **Authentication → Users**, create the administrator account using an email address you control. Disable email confirmation for this manually created account if the project requires it.
5. Copy that user's UUID from the Users page.
6. In SQL Editor, run the following after replacing the placeholder with the UUID:
   `insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');`
7. Open the deployed administrator portal and sign in with that email and the password you set in Supabase Auth.

Do not put a Supabase Secret/service_role key or any account password in this repository. The browser portal uses only the Publishable key. The SQL schema creates a public read path for reference metadata and published updates, while write access is restricted to administrator accounts. PDF objects are in the public-read `reference-files` bucket; only admins can upload, update or delete them.

## Existing app features
- Android APK and Web app are built with Flutter.
- Weather feed currently reads the separate `live-data` branch.
- NOTAM source integration is not yet complete; operational use must rely on official AIS/NOTAM channels.
- The admin CMS is the first management layer. The Flutter app's Reference and Daily Updates screens still need to be connected to the CMS tables so published changes appear in the app.

## Build and deployment
- `.github/workflows/build-apk.yml` builds the Android release APK.
- `.github/workflows/build-web.yml` builds Flutter Web, copies the admin portal into `/admin/`, and deploys both through GitHub Pages.
- GitHub repository **Settings → Pages → Build and deployment → Source** must be set to **GitHub Actions**.
