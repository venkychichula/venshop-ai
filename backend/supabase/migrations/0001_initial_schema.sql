-- Venshop AI - initial database schema
-- Apply this migration only to the NEW Venshop AI Supabase project.
-- Catalog and price facts are publicly readable; writes are reserved for trusted backend jobs.
-- User-owned records are protected by Row Level Security (RLS).

create or replace function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

-- ---------------------------------------------------------------------------
-- Product catalogue
-- ---------------------------------------------------------------------------

create table public.products (
    id uuid primary key default gen_random_uuid(),
    canonical_name text not null,
    brand text,
    model_number text,
    category text,
    description text,
    attributes jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint products_canonical_name_not_blank
        check (length(trim(canonical_name)) > 0)
);

create index products_name_search_idx
    on public.products using gin (to_tsvector('simple', canonical_name));
create index products_brand_idx on public.products (brand);
create index products_category_idx on public.products (category);

create trigger products_set_updated_at
before update on public.products
for each row execute function public.set_updated_at();

-- Retailer directory. Store a retailer once, then attach many offers to it.
create table public.retailers (
    id uuid primary key default gen_random_uuid(),
    name text not null unique,
    website_url text,
    logo_url text,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint retailers_name_not_blank check (length(trim(name)) > 0)
);

create trigger retailers_set_updated_at
before update on public.retailers
for each row execute function public.set_updated_at();

-- A product can have multiple retailer offers, sellers, or listing identifiers.
create table public.retailer_offers (
    id uuid primary key default gen_random_uuid(),
    product_id uuid not null references public.products(id) on delete cascade,
    retailer_id uuid not null references public.retailers(id) on delete restrict,
    external_product_id text,
    seller_name text,
    product_url text not null,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),
    constraint retailer_offers_url_not_blank check (length(trim(product_url)) > 0),
    constraint retailer_offers_external_id_unique
        unique (retailer_id, external_product_id)
);

create index retailer_offers_product_idx on public.retailer_offers (product_id);
create index retailer_offers_retailer_idx on public.retailer_offers (retailer_id);
create index retailer_offers_active_idx on public.retailer_offers (is_active);

create trigger retailer_offers_set_updated_at
before update on public.retailer_offers
for each row execute function public.set_updated_at();

-- Immutable observations: never overwrite an old price with a new one.
-- Estimated/unavailable prices must not be stored as verified observations.
create table public.price_observations (
    id uuid primary key default gen_random_uuid(),
    offer_id uuid not null references public.retailer_offers(id) on delete cascade,
    price_amount numeric(12, 2) not null,
    list_price_amount numeric(12, 2),
    currency char(3) not null default 'INR',
    availability text not null default 'unknown'
        check (availability in ('in_stock', 'out_of_stock', 'unknown')),
    source_type text not null
        check (source_type in ('official_api', 'retailer_page', 'manual')),
    verification_status text not null default 'verified'
        check (verification_status in ('verified', 'unverified')),
    source_url text not null,
    observed_at timestamptz not null default now(),
    constraint price_observations_non_negative
        check (price_amount >= 0 and (list_price_amount is null or list_price_amount >= 0)),
    constraint price_observations_currency_uppercase
        check (currency = upper(currency)),
    constraint price_observations_source_not_blank
        check (length(trim(source_url)) > 0)
);

create index price_observations_offer_time_idx
    on public.price_observations (offer_id, observed_at desc);
create index price_observations_verified_time_idx
    on public.price_observations (verification_status, observed_at desc);

-- Store source-attributed aggregate review facts, not copied review text.
create table public.product_review_summaries (
    id uuid primary key default gen_random_uuid(),
    product_id uuid not null references public.products(id) on delete cascade,
    source_name text not null,
    source_url text not null,
    average_rating numeric(3, 2),
    review_count integer,
    observed_at timestamptz not null default now(),
    is_verified boolean not null default false,
    constraint review_rating_range
        check (average_rating is null or (average_rating >= 0 and average_rating <= 5)),
    constraint review_count_non_negative
        check (review_count is null or review_count >= 0),
    constraint review_source_not_blank
        check (length(trim(source_name)) > 0 and length(trim(source_url)) > 0)
);

create index product_review_summaries_product_time_idx
    on public.product_review_summaries (product_id, observed_at desc);

-- ---------------------------------------------------------------------------
-- Authenticated user data
-- ---------------------------------------------------------------------------

-- Supabase Auth owns authentication credentials. This table stores only app profile data.
create table public.profiles (
    user_id uuid primary key references auth.users(id) on delete cascade,
    display_name text,
    preferences jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create table public.wishlist_items (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    product_id uuid not null references public.products(id) on delete cascade,
    target_price_amount numeric(12, 2),
    target_price_currency char(3) not null default 'INR',
    created_at timestamptz not null default now(),
    constraint wishlist_target_price_non_negative
        check (target_price_amount is null or target_price_amount >= 0),
    constraint wishlist_user_product_unique unique (user_id, product_id)
);

create index wishlist_items_user_created_idx
    on public.wishlist_items (user_id, created_at desc);

create table public.search_history (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    query_text text not null,
    filters jsonb not null default '{}'::jsonb,
    created_at timestamptz not null default now(),
    constraint search_history_query_not_blank check (length(trim(query_text)) > 0)
);

create index search_history_user_created_idx
    on public.search_history (user_id, created_at desc);

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------

alter table public.products enable row level security;
alter table public.retailers enable row level security;
alter table public.retailer_offers enable row level security;
alter table public.price_observations enable row level security;
alter table public.product_review_summaries enable row level security;
alter table public.profiles enable row level security;
alter table public.wishlist_items enable row level security;
alter table public.search_history enable row level security;

-- Public catalogue access is read-only. Backend ingestion uses trusted credentials.
create policy "Public can read products"
on public.products for select to anon, authenticated using (true);

create policy "Public can read retailers"
on public.retailers for select to anon, authenticated using (true);

create policy "Public can read retailer offers"
on public.retailer_offers for select to anon, authenticated using (true);

create policy "Public can read price observations"
on public.price_observations for select to anon, authenticated using (true);

create policy "Public can read review summaries"
on public.product_review_summaries for select to anon, authenticated using (true);

-- Users can access only their own profile and personal shopping records.
create policy "Users can read own profile"
on public.profiles for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can create own profile"
on public.profiles for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can update own profile"
on public.profiles for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can manage own wishlist"
on public.wishlist_items for all to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users can read own search history"
on public.search_history for select to authenticated
using ((select auth.uid()) = user_id);

create policy "Users can add own search history"
on public.search_history for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "Users can delete own search history"
on public.search_history for delete to authenticated
using ((select auth.uid()) = user_id);

-- Explicit grants complement RLS. No anonymous write privileges are granted.
grant select on
    public.products,
    public.retailers,
    public.retailer_offers,
    public.price_observations,
    public.product_review_summaries
to anon, authenticated;

grant select, insert, update on public.profiles to authenticated;
grant select, insert, update, delete on public.wishlist_items to authenticated;
grant select, insert, delete on public.search_history to authenticated;

-- Do not add policies or grants that allow anon/authenticated clients to write
-- catalogue, retailer, offer, price, or review data. Use a protected backend job.
