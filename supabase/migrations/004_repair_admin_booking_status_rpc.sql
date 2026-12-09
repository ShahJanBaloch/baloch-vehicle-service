-- Repair deployments where migration 003 was not applied or the RPC is
-- missing from PostgREST's schema cache.
CREATE OR REPLACE FUNCTION public.admin_update_booking_status(
    p_booking_id UUID,
    p_new_status TEXT,
    p_confirmed_date DATE,
    p_confirmed_time TIME,
    p_cancellation_reason TEXT
)
RETURNS SETOF public.bookings
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
DECLARE
    current_status TEXT;
BEGIN
    IF auth.jwt() -> 'app_metadata' ->> 'role' IS DISTINCT FROM 'admin' THEN
        RAISE EXCEPTION 'Administrator role required'
            USING ERRCODE = '42501';
    END IF;

    SELECT booking.status
    INTO current_status
    FROM public.bookings AS booking
    WHERE booking.id = p_booking_id
    FOR UPDATE;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Booking not found'
            USING ERRCODE = 'P0002';
    END IF;

    IF NOT COALESCE((
        (current_status = 'requested' AND p_new_status IN ('confirmed', 'cancelled'))
        OR (current_status = 'confirmed' AND p_new_status IN ('vehicle_received', 'cancelled'))
        OR (current_status = 'vehicle_received' AND p_new_status IN ('in_progress', 'cancelled'))
        OR (current_status = 'in_progress' AND p_new_status IN ('completed', 'cancelled'))
    ), FALSE) THEN
        RAISE EXCEPTION 'Invalid booking status transition'
            USING ERRCODE = '22023';
    END IF;

    IF p_new_status = 'cancelled'
       AND NULLIF(BTRIM(p_cancellation_reason), '') IS NULL THEN
        RAISE EXCEPTION 'A cancellation reason is required'
            USING ERRCODE = '22023';
    END IF;

    UPDATE public.bookings AS booking
    SET
        status = p_new_status,
        confirmed_date = CASE
            WHEN p_new_status = 'confirmed'
                THEN COALESCE(p_confirmed_date, booking.preferred_date)
            ELSE booking.confirmed_date
        END,
        confirmed_time = CASE
            WHEN p_new_status = 'confirmed'
                THEN COALESCE(p_confirmed_time, booking.preferred_time)
            ELSE booking.confirmed_time
        END,
        cancellation_reason = CASE
            WHEN p_new_status = 'cancelled' THEN BTRIM(p_cancellation_reason)
            ELSE booking.cancellation_reason
        END,
        cancelled_at = CASE
            WHEN p_new_status = 'cancelled' THEN NOW()
            ELSE booking.cancelled_at
        END,
        updated_at = NOW()
    WHERE booking.id = p_booking_id;

    RETURN QUERY
    SELECT booking.*
    FROM public.bookings AS booking
    WHERE booking.id = p_booking_id;
END;
$$;

REVOKE ALL ON FUNCTION public.admin_update_booking_status(UUID, TEXT, DATE, TIME, TEXT)
    FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.admin_update_booking_status(UUID, TEXT, DATE, TIME, TEXT)
    TO authenticated;

NOTIFY pgrst, 'reload schema';
