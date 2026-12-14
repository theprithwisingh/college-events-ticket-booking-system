-- ─────────────────────────────────────────────────────────────
-- Lock down booking status and price
-- ─────────────────────────────────────────────────────────────
--
-- Before this migration, a signed-in student could insert or update
-- their own booking directly through the Supabase API with any status
-- (e.g. CONFIRMED) and any amount, and get a ticket without paying.
--
-- From now on:
--   * students can only create PENDING bookings for themselves; the
--     price and the 10-minute hold are set by the database, not the
--     browser
--   * only admins, or the server using the service-role key (for
--     example after a verified Razorpay webhook), can change a booking
--     after it is created
-- ─────────────────────────────────────────────────────────────

create or replace function public.enforce_student_booking_insert()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  tier_price integer;
begin
  -- The server (service role, no signed-in user) and admins keep full control
  if auth.uid() is null or public.get_my_role() = 'ADMIN' then
    return new;
  end if;

  select price_inr into tier_price
  from public.ticket_tiers
  where id = new.tier_id
    and event_id = new.event_id;

  if tier_price is null then
    raise exception 'unknown ticket tier for this event'
      using errcode = '23503';
  end if;

  new.buyer_id := auth.uid();
  new.status := 'PENDING';
  new.total_amount_inr := tier_price * new.quantity;
  new.razorpay_order_id := null;
  new.razorpay_payment_id := null;
  new.expires_at := now() + interval '10 minutes';
  return new;
end;
$$;

-- Runs before validate_booking_tier (triggers fire in name order)
create trigger enforce_student_booking_insert
before insert on public.bookings
for each row
execute function public.enforce_student_booking_insert();

-- Students can no longer update bookings; only admins (and the service role,
-- which bypasses RLS) can.
drop policy if exists bookings_update on public.bookings;

create policy bookings_update on public.bookings
for update to authenticated
using (public.get_my_role() = 'ADMIN')
with check (public.get_my_role() = 'ADMIN');
