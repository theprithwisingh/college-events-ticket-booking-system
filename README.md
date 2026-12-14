# CampusPass — College Event Ticketing MVP

**Replaces Google Forms, fake UPI screenshots and manual Excel attendance sheets with one flow: book, pay, get a pass, scan at the gate, export attendance.**

🔗 **Live demo (demo mode, sample data):** https://campuspass-taupe.vercel.app
<!-- 🎥 **2-minute walkthrough:** [Loom link] -->

> **Project status:** the full product runs as a clickable **demo mode** with sample data, so every screen and flow can be tried without an account. The production database (Supabase PostgreSQL with row-level security) is designed and migrated; connecting the screens to it and adding live Razorpay payments is the next milestone. Demo data resets when you refresh.

---

## The problem it solves

College clubs sell event passes through Google Forms and UPI screenshots. That leads to oversold events, fake payment proofs, long queues at the gate and hours of spreadsheet work to send attendance to faculty. CampusPass covers the whole loop for organizers, gate volunteers and students.

<!-- SCREENSHOTS: add images to docs/screenshots/ with these names, then remove the comment markers.
## Screenshots

| Event page & booking | Checkout with hold timer |
|---|---|
| ![Event page](./docs/screenshots/event.png) | ![Checkout](./docs/screenshots/checkout.png) |
| **Ticket passes** | **Gate scanner** |
| ![My tickets](./docs/screenshots/tickets.png) | ![Scanner](./docs/screenshots/scanner.png) |
| **Admin dashboard** | **CSV exports** |
| ![Admin](./docs/screenshots/admin.png) | ![Exports](./docs/screenshots/exports.png) |
-->

## Key features

**For students**
- One-time onboarding: name, roll number, department and semester
- Pick a ticket tier and book 1–6 passes, entering each friend's details up front
- Live remaining capacity, counting confirmed bookings and unexpired holds so tiers can't oversell
- 7-minute checkout hold with a countdown; free (₹0) events skip payment entirely
- Ticket vault with one pass per attendee, saved as an image to share on WhatsApp

**For gate volunteers**
- Full-screen green / red result with a beep and vibration on each scan
- Blocks duplicate entries and shows when a pass was already checked in
- Manual check-in by roll number or 6-character booking code when a phone screen is cracked

**For organizers (admin)**
- Create events with up to 4 ticket tiers (price, capacity, max per order) and publish / unpublish them
- Dashboard with tickets sold, gross revenue and late-payment refund flags
- Assign team roles (admin, volunteer, student)
- One-click CSV exports: **OD attendance** (only people actually checked in) and **finance reconciliation**

**Demo mode:** switch between the student, volunteer and admin views to try every flow.

## Tech stack

| Layer | Tools |
|---|---|
| Frontend | Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS v4 |
| Monorepo | Turborepo + pnpm workspaces |
| Database & auth | Supabase: PostgreSQL, Auth, row-level security (RLS) |
| Validation | Zod |
| Payments (next milestone) | Razorpay Standard Checkout + signed webhooks |

## Architecture & data model

```mermaid
flowchart LR
  S[Student] --> W[Next.js app]
  V[Volunteer scanner] --> W
  A[Admin dashboard] --> W
  W --> DB[(Supabase PostgreSQL<br/>RLS by role)]
  W -. next milestone .-> R[Razorpay checkout<br/>+ webhook]
```

- **5 tables:** `profiles` (with role), `events`, `ticket_tiers`, `bookings`, `tickets`
- **Database rules:** check constraints on prices, capacity and order size; a trigger that keeps each booking inside its tier's limits; a unique Razorpay payment ID to stop double-processing
- **Row-level security:** students see only their own bookings and tickets, volunteers can check tickets in, only admins can create events and tiers
- **Payment safety:** students can only create *pending* bookings; the price and 10-minute hold are set by the database, and only the server or an admin can mark a booking as paid
- **Product docs:** the full [PRD](./docs/PRD.md) and [UI specification](./docs/UI_SPEC.md) explain every decision, including what was deliberately cut from v0.1

## Quick local setup

**You need:** Node.js 20+ and pnpm.

```bash
git clone https://github.com/theprithwisingh/college-events-ticket-booking-system.git campuspass
cd campuspass
pnpm install
pnpm dev              # open http://localhost:3000
```

Demo mode needs no environment variables. To work on the Supabase connection, copy `.env.example` to `apps/web/.env.local`, fill in your project's keys, and apply the migrations in `supabase/migrations`.

## Roadmap

- [ ] Connect all screens to Supabase (auth, events, bookings, tickets)
- [ ] Razorpay checkout and signed, idempotent payment webhooks
- [ ] Atomic capacity reservation in a single database function
- [ ] Real camera QR scanning with signed ticket codes
- [ ] Pilot with one college event (200–500 attendees)

## About the developer

Built by **Prithwi Singh**, a full-stack developer working with Next.js, React, Supabase and PostgreSQL.
I take MVPs from requirements doc to working product, and build AI features and API integrations for startups.

✉️ theprithwisingh@gmail.com <!-- · 💼 Hire me on Upwork: [your Upwork profile link] -->
