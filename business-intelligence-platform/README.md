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
5. Run `npm run dev` and open http://localhost:3000.

The CEO dashboard currently uses clearly labeled illustrative demo data. Department pages are scaffolds until database migrations and secure data workflows are connected. Never enter confidential company information into the demo build.

## Deployment
Configure the Vercel project Root Directory as `business-intelligence-platform`. Add the two Supabase public environment variables in Vercel after creating the Supabase project. Do not add service-role keys to client-side environment variables.

## Current milestone
- Responsive executive dashboard shell
- Department navigation
- Illustrative KPI cards and charts
- Explicit demo-data labeling
- Supabase client bootstrap
- Further work: schema/RLS migrations, authentication flows, CRUD screens, KPI calculation services, imports and exports.
