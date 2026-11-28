# Food Quest Ghana Fast Food — starter project

A responsive React + TypeScript starter for a Ghanaian fast-food ordering experience. Includes menu browsing, meal customisation, pepper slider (1–100%), vegetables, toppings, allergy notes, cart, demo checkout, order status admin panel and customer support chat. Menu/prices are sample defaults and editable in source before backend integration.

## Quick start
1. Install Node.js LTS (18+ recommended).
2. Extract this ZIP, open a terminal in this folder.
3. Run `npm install`.
4. Run `npm run dev` and open the local URL shown (normally http://localhost:5173).

The app works in browser demo mode without Supabase: cart, orders and chat are stored in local browser storage. Demo checkout does not charge money.

## Connect Supabase
1. Create a project at https://supabase.com and open SQL Editor.
2. Run the full contents of `supabase/schema.sql`.
3. In Supabase project settings, copy Project URL and anon/public key.
4. Copy `.env.example` to `.env.local`, fill in `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
5. Restart `npm run dev`.

**Security notice:** The included SQL has intentionally permissive demo policies to make the starter easy to test. Do not deploy with those policies as-is. Before a public launch, implement Supabase Auth, staff/admin role enforcement, safe policies for customer-owned orders and conversations, payment verification via server-side functions, rate limits, and moderation/abuse protection. Never expose service-role keys in frontend environment variables.

## Current prototype vs production work
- Implemented in browser: menu UI, custom meal options, pepper level, veggie/topping selections, allergy and kitchen notes, cart math, demo checkout, local order list/status management, local chat.
- Database schema included: menu, toppings, veggies, customers, orders, order line items, preorders, conversations, messages, payments, refunds, profiles.
- Supabase connection detection included; database menu read check and order/message inserts are starter hooks. The UI remains demo-first until the database integration is fully wired and RLS is hardened.
- Payment gateway is not active yet. Paystack integration needs server-side initialization, callback verification and webhook processing; demo checkout intentionally does not claim payment.
- Live chat in this starter is local-only; Supabase Realtime channel subscription and secure conversation permissions must be completed before production.

## Price defaults (GH₵)
Meals: Indomie 25–60; Spaghetti 30–70; Fried rice 35–90; Jollof 35–90; Banku & Otro stew 35–100; Fried yam preorder 25–60.
Extras: Fried chicken 20–45; gizzard 15–35; fried egg 5–12; canned beef 10–25.
These are starter suggestions, not validated restaurant pricing.
