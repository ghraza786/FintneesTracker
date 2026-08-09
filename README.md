# AI Fitness Coach

Full-stack fitness tracking app: React + Vite frontend, Supabase for auth/database/storage/real-time, Tailwind for styling.

## What's included

- Auth (sign up, sign in, forgot password) via Supabase Auth
- User profile + avatar upload
- Fitness goals with progress tracking
- Diet plan + meals (CRUD)
- Workout plan + exercises (CRUD, mark complete)
- Daily habit tracking with streaks
- Progress tracking (weight log + chart)
- Body image uploads (Supabase Storage)
- AI chatbot page (calls a backend endpoint you provide)
- Dashboard pulling together goals, habits, and progress
- Basic admin panel: stats, user list/search, user detail, role management
- Real-time hook (`useRealtime`) ready to wire into any table

## 1. Install dependencies

```bash
npm install
```

## 2. Create a Supabase project

1. Go to [supabase.com](https://supabase.com) and create a new project.
2. In the SQL editor, run everything in `supabase-schema.sql` — it creates all
   tables, the `body-images` storage bucket, and row-level security policies
   so each user can only see their own data (admins can read all profiles).
3. Copy your project URL and anon key from **Project settings → API**.

## 3. Environment variables

Copy `.env.example` to `.env` and fill in your values:

```bash
cp .env.example .env
```

```
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key
VITE_AI_API_URL=/api/chat
```

## 4. AI chatbot — important

`chatService.js` calls `VITE_AI_API_URL` with the conversation and expects
`{ reply: "..." }` back. **Do not put an AI API key directly in the frontend**
— it would be visible to anyone who opens dev tools. Instead, deploy a small
backend (a Supabase Edge Function is the easiest option) that:

1. Receives `{ messages: [...] }`
2. Calls your AI provider's API using a key stored as a server-side secret
3. Returns `{ reply: "..." }`

Point `VITE_AI_API_URL` at that function's URL once it's deployed.

## 5. Run it

```bash
npm run dev
```

Open http://localhost:5173.

## 6. Making yourself an admin

After signing up once, run this in the Supabase SQL editor (replace the
email):

```sql
update profiles set role = 'admin' where email = 'you@example.com';
```

Then visit `/admin`.

## Project structure

```
src/
  components/   reusable UI, grouped by feature
  pages/        route-level screens (auth, user, admin)
  services/     all Supabase calls — the only place that talks to the DB
  hooks/        thin React wrappers around services + local state
  context/      AuthContext (session, profile) and FitnessContext (shared UI state)
  routes/       route table + ProtectedRoute / AdminRoute guards
  utils/        constants, validation, formatting, small helpers
  config/       AI chatbot config
```

## Design notes

The UI uses a "training log / scoreboard" visual direction: warm paper
background, signal-orange accent, condensed display type for headings, and
monospace for every number so stats line up like a scoreboard. Tokens live in
`src/index.css` under `@theme` — change them there to re-skin the whole app.

## Known limitations / next steps

- No automated tests yet.
- The chatbot needs a real backend endpoint (see step 4) before it will work.
- Admin role assignment is manual via SQL — a proper invite/promote flow
  would be a good next feature.
- Image moderation/resizing isn't handled — uploads go straight to storage.
