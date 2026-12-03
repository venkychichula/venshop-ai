# Venshop AI database design

## Separate Supabase project

Venshop AI must use a newly created Supabase project. It must not reuse the ShopZen project, credentials, tables, backups, or user records.

The initial schema is in:
`backend/supabase/migrations/0001_initial_schema.sql`

Apply migrations only to the Venshop AI Supabase project.

## Data model

| Table | Purpose |
| --- | --- |
| `products` | Canonical product identity and normalized attributes |
| `retailers` | Retailer directory |
| `retailer_offers` | A retailer's listing for a canonical product |
| `price_observations` | Time-stamped, source-attributed price observations |
| `product_review_summaries` | Source-attributed aggregate ratings and review counts |
| `profiles` | App profile/preferences linked to Supabase Auth |
| `wishlist_items` | User-owned saved products and optional target prices |
| `search_history` | User-owned search history and filters |

## Price integrity rules

- A price observation is a dated fact, not a mutable current-price field.
- Keep the source URL, source type, verification status, and observation time.
- Only verified source-backed values should be presented as verified prices.
- Do not store an estimate as a verified observation.
- If a retailer price cannot be confirmed, report it as unavailable rather than inventing a value.
- The latest observation is not automatically fresh; application logic must apply a freshness window.

## Security model

- Supabase Auth owns passwords and authentication credentials. Do not create a second password table.
- RLS is enabled on every application table.
- Public/anonymous users can read the product catalogue and source-attributed market facts, but cannot write them.
- Authenticated users can read/update only their own profile and access only their own wishlist and search history.
- Catalogue ingestion and retailer data writes must happen through a trusted backend path.
- Never expose a Supabase service-role key in browser code, GitHub, logs, or public documentation.

## Migration workflow

1. Create a new Supabase project for Venshop AI.
2. Open its SQL Editor.
3. Review and run `0001_initial_schema.sql`.
4. Confirm all eight tables exist and RLS is enabled.
5. Keep project URL and keys out of the repository. Add them later as deployment environment variables when the backend integration is implemented.

## Not implemented yet

This migration defines the initial schema only. It does not create a Supabase project, connect the FastAPI app, implement sign-in, or deploy retailer ingestion jobs. Those steps will be handled separately and tested before release.
