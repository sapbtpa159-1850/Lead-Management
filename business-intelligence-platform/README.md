# Business Intelligence & Management Platform

A modular manufacturing-first business management and intelligence application.

## Stack
- Next.js App Router + React + TypeScript
- Tailwind CSS v4
- Supabase (PostgreSQL + Auth)
- Recharts

## Run locally
1. Install Node.js 20.9+.
2. From this directory run `npm install`.
3. Copy `.env.example` to `.env.local`.
4. Add your Supabase project URL and anon/publishable key.
5. In Supabase SQL Editor, apply migrations in order:
   - `supabase/migrations/0001_initial_schema.sql`
   - `supabase/migrations/0002_auth_onboarding.sql`
6. Run `npm run dev` and open http://localhost:3000.
7. Open `/login` to sign in or create an account. New signups bootstrap a separate organization and Head Office branch through a database trigger.

## Current implementation status
- Responsive executive dashboard shell and department navigation.
- Explicit illustrative-demo-data labeling on the executive dashboard.
- Supabase browser client bootstrap.
- Supabase sign-in and organization signup screen.
- Initial organization-scoped schema and RLS policies.
- Signup trigger that creates an organization, initial branch and owner profile.
- Owner/director policies for organization, branch and department administration.

The dashboard's displayed metrics and orders are still illustrative sample content, not connected company records. Department workspaces, authenticated route enforcement, database CRUD, live KPI calculations, imports/exports, and reports remain to be implemented. Do not enter confidential company data or use demo figures for decisions.

## Security and configuration
- Only the Supabase project URL and anon/publishable key belong in the browser environment.
- Never expose a Supabase service-role key in frontend code.
- Configure Supabase email confirmation and password policies in the Supabase project.
- Apply and review RLS migrations in a non-production Supabase project before using real business data.
- The current auth screen is an initial workflow; protected-route enforcement and permission-aware server-side data access are not yet complete.

## Deployment
Configure the Vercel project Root Directory as `business-intelligence-platform`. Add the two Supabase public environment variables in Vercel after creating the Supabase project. Apply migrations to the target Supabase database before enabling real users. Do not treat deployment as production-ready until authorization, data workflows and security tests are completed.
