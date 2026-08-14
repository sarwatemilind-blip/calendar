ADONIS DOCTOR CALENDAR STUDIO — V37 BACKEND PREPARATION

V36 is retained unchanged for the working calendar engine.
This package adds the production backend specification.

NEXT SETUP:
1. Create/open the Supabase project.
2. Open SQL Editor.
3. Run supabase_schema.sql.
4. Create MR users in Supabase Authentication.
5. Insert their records in public.mrs with the same email addresses.
6. Copy the Project URL and anon/public key into supabase-config.js.
7. Do NOT use the service_role key in the browser.
8. Then connect the app's Save to Admin and Admin Dashboard buttons.

DATABASE:
mrs
- employee_code
- name
- hq
- state
- email
- active

calendars
- MR
- doctor
- specialty
- year
- theme
- original photo path
- cutout photo path
- PDF path
- status
- timestamps

STORAGE:
doctor-photos
calendar-pdfs

WORKFLOW:
MR Login → Capture/Gallery → Background Removal → Generate A5 Calendar
→ Save to Admin → Supabase → Admin Dashboard → Approve/Download PDF

IMPORTANT:
The working calendar rendering should not be rewritten unnecessarily.
The Sydney PDF fix and A5 rendering from V36 must be preserved.
