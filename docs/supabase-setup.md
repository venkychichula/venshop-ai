# Create the Venshop AI Supabase project

This guide is for a brand-new Supabase project. Do not select or reuse the existing ShopZen project.

## 1. Create a project

1. Sign in at https://supabase.com/dashboard.
2. Choose **New project**.
3. If prompted, create a new organization or use an organization you control.
4. Set the project name to `venshop-ai`.
5. Generate a strong, unique database password and save it in a password manager.
6. Choose a region close to your expected users. For an India-first product, compare the available India/South Asia region options and their current availability.
7. Select the Free plan if it meets the current limits and usage needs.
8. Create the project and wait for provisioning to finish.

## 2. Apply the schema

1. Open the new project's **SQL Editor**.
2. Open `backend/supabase/migrations/0001_initial_schema.sql` from this repository.
3. Review the SQL and run it in the new project's SQL Editor.
4. Open **Table Editor** and confirm these tables exist:
   - `products`
   - `retailers`
   - `retailer_offers`
   - `price_observations`
   - `product_review_summaries`
   - `profiles`
   - `wishlist_items`
   - `search_history`
5. Confirm Row Level Security is enabled on all eight tables.

## 3. Protect credentials

- Never commit the database password, service-role key, or any real project secret.
- Never put a service-role key in frontend/browser environment variables.
- Do not paste credentials into public GitHub issues, commits, or chat messages.
- We will add the required values to local environment files and Render environment settings only when the backend connection is implemented.

## 4. Verify before connecting the app

Do not connect Venshop AI to Supabase until the migration has been applied and the table/RLS checks are complete. The app integration will be implemented as a separate database module with tests.
