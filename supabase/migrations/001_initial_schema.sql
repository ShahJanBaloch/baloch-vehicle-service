-- Baloch Vehicle Service - Database Schema
-- Run this in Supabase SQL Editor

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. Profiles table (extends auth.users)
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    email TEXT NOT NULL,
    phone TEXT,
    avatar_url TEXT,
    address TEXT,
    city TEXT,
    country TEXT,
    date_of_birth DATE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 2. Vehicles table
CREATE TABLE vehicles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    vehicle_type TEXT NOT NULL CHECK (vehicle_type IN ('Car', 'SUV', 'Truck', 'Motorcycle', 'Van', 'Other')),
    brand TEXT NOT NULL,
    model TEXT NOT NULL,
    manufacturing_year INTEGER NOT NULL CHECK (manufacturing_year >= 1900 AND manufacturing_year <= EXTRACT(YEAR FROM NOW()) + 1),
    registration_number TEXT NOT NULL,
    fuel_type TEXT NOT NULL CHECK (fuel_type IN ('Petrol', 'Diesel', 'Electric', 'Hybrid', 'CNG', 'LPG')),
    current_mileage INTEGER NOT NULL DEFAULT 0 CHECK (current_mileage >= 0),
    image_url TEXT,
    vin TEXT,
    color TEXT,
    engine_size TEXT,
    transmission_type TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id, registration_number)
);

-- 3. Service Categories table
CREATE TABLE service_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    category_name TEXT NOT NULL UNIQUE,
    description TEXT,
    icon_name TEXT,
    display_order INTEGER DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. Bookings table
CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    vehicle_id UUID NOT NULL REFERENCES vehicles(id) ON DELETE CASCADE,
    service_category_id UUID NOT NULL REFERENCES service_categories(id) ON DELETE RESTRICT,
    service_description TEXT,
    preferred_date DATE NOT NULL,
    preferred_time TIME NOT NULL,
    status TEXT NOT NULL DEFAULT 'requested' CHECK (status IN ('requested', 'confirmed', 'vehicle_received', 'in_progress', 'completed', 'cancelled')),
    booking_reference TEXT NOT NULL UNIQUE,
    confirmed_date DATE,
    confirmed_time TIME,
    mechanic_notes TEXT,
    cancellation_reason TEXT,
    cancelled_at TIMESTAMPTZ,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 5. Service Records table
CREATE TABLE service_records (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    booking_id UUID NOT NULL REFERENCES bookings(id) ON DELETE CASCADE,
    vehicle_id UUID NOT NULL REFERENCES vehicles(id) ON DELETE CASCADE,
    service_date DATE NOT NULL,
    service_description TEXT NOT NULL,
    service_cost DECIMAL(10, 2) NOT NULL DEFAULT 0 CHECK (service_cost >= 0),
    mileage_at_service INTEGER NOT NULL CHECK (mileage_at_service >= 0),
    mechanic_notes TEXT,
    parts_replaced TEXT[],
    next_service_due DATE,
    next_service_mileage INTEGER,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- 6. Notifications table
CREATE TABLE notifications (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    type TEXT,
    reference_id TEXT,
    metadata JSONB,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 7. Notification Preferences table
CREATE TABLE notification_preferences (
    user_id UUID PRIMARY KEY REFERENCES profiles(id) ON DELETE CASCADE,
    booking_confirmations BOOLEAN DEFAULT TRUE,
    service_updates BOOLEAN DEFAULT TRUE,
    service_completion BOOLEAN DEFAULT TRUE,
    maintenance_reminders BOOLEAN DEFAULT TRUE,
    promotional_offers BOOLEAN DEFAULT TRUE,
    push_enabled BOOLEAN DEFAULT TRUE,
    email_enabled BOOLEAN DEFAULT TRUE,
    sms_enabled BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for performance
CREATE INDEX idx_vehicles_user_id ON vehicles(user_id);
CREATE INDEX idx_bookings_user_id ON bookings(user_id);
CREATE INDEX idx_bookings_vehicle_id ON bookings(vehicle_id);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_preferred_date ON bookings(preferred_date);
CREATE INDEX idx_service_records_vehicle_id ON service_records(vehicle_id);
CREATE INDEX idx_service_records_booking_id ON service_records(booking_id);
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
CREATE INDEX idx_notifications_is_read ON notifications(is_read);
CREATE INDEX idx_notifications_created_at ON notifications(created_at DESC);

-- Updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply updated_at triggers
CREATE TRIGGER update_profiles_updated_at BEFORE UPDATE ON profiles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_vehicles_updated_at BEFORE UPDATE ON vehicles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_bookings_updated_at BEFORE UPDATE ON bookings FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_service_records_updated_at BEFORE UPDATE ON service_records FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_notification_preferences_updated_at BEFORE UPDATE ON notification_preferences FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Row Level Security (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE service_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE notification_preferences ENABLE ROW LEVEL SECURITY;

-- RLS Policies

-- Profiles: Users can only see/update their own profile
CREATE POLICY "Users can view own profile" ON profiles FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON profiles FOR INSERT WITH CHECK (auth.uid() = id);

-- Vehicles: Users can only access their own vehicles
CREATE POLICY "Users can view own vehicles" ON vehicles FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own vehicles" ON vehicles FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own vehicles" ON vehicles FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can delete own vehicles" ON vehicles FOR DELETE USING (auth.uid() = user_id);

-- Service Categories: Public read access for active categories
CREATE POLICY "Anyone can view active categories" ON service_categories FOR SELECT USING (is_active = TRUE);

-- Bookings: Users can only access their own bookings
CREATE POLICY "Users can view own bookings" ON bookings FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own bookings" ON bookings FOR INSERT WITH CHECK (auth.uid() = user_id);
CREATE POLICY "Users can update own bookings" ON bookings FOR UPDATE USING (auth.uid() = user_id);

-- Service Records: Users can only access their own service records (via vehicle ownership)
CREATE POLICY "Users can view own service records" ON service_records FOR SELECT USING (
    EXISTS (SELECT 1 FROM vehicles WHERE vehicles.id = service_records.vehicle_id AND vehicles.user_id = auth.uid())
);
CREATE POLICY "Users can insert own service records" ON service_records FOR INSERT WITH CHECK (
    EXISTS (SELECT 1 FROM vehicles WHERE vehicles.id = service_records.vehicle_id AND vehicles.user_id = auth.uid())
);

-- Notifications: Users can only access their own notifications
CREATE POLICY "Users can view own notifications" ON notifications FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own notifications" ON notifications FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "System can insert notifications" ON notifications FOR INSERT WITH CHECK (TRUE);

-- Notification Preferences: Users can only access their own preferences
CREATE POLICY "Users can view own notification preferences" ON notification_preferences FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Users can update own notification preferences" ON notification_preferences FOR UPDATE USING (auth.uid() = user_id);
CREATE POLICY "Users can insert own notification preferences" ON notification_preferences FOR INSERT WITH CHECK (auth.uid() = user_id);

-- Default Service Categories
INSERT INTO service_categories (category_name, description, icon_name, display_order, is_active) VALUES
('General Maintenance', 'Routine maintenance services', 'build', 1, TRUE),
('Oil Change', 'Engine oil and filter replacement', 'local_gas_station', 2, TRUE),
('Brake Service', 'Brake inspection and repair', 'directions_car', 3, TRUE),
('Tire Service', 'Tire rotation, balancing, replacement', 'tire_repair', 4, TRUE),
('Battery Service', 'Battery testing and replacement', 'battery_charging_full', 5, TRUE),
('AC Service', 'Air conditioning repair and recharge', 'ac_unit', 6, TRUE),
('Engine Diagnostics', 'Computer diagnostics and repair', 'engineering', 7, TRUE),
('Transmission Service', 'Transmission fluid and repair', 'settings', 8, TRUE),
('Suspension Service', 'Shocks, struts, alignment', 'terrain', 9, TRUE),
('Electrical Service', 'Electrical system repair', 'electrical_services', 10, TRUE);

-- Function to generate booking reference
CREATE OR REPLACE FUNCTION generate_booking_reference()
RETURNS TEXT AS $$
DECLARE
    ref TEXT;
BEGIN
    ref := 'BVS' || TO_CHAR(NOW(), 'YYYYMMDD') || LPAD((EXTRACT(EPOCH FROM NOW()) * 1000)::INT % 10000 ::TEXT, 4, '0');
    RETURN ref;
END;
$$ LANGUAGE plpgsql;

-- Trigger to auto-generate booking reference
CREATE OR REPLACE FUNCTION set_booking_reference()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.booking_reference IS NULL OR NEW.booking_reference = '' THEN
        NEW.booking_reference := generate_booking_reference();
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_booking_reference
    BEFORE INSERT ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION set_booking_reference();

-- Function to create service record from completed booking
CREATE OR REPLACE FUNCTION create_service_record_from_booking()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.status = 'completed' AND OLD.status != 'completed' THEN
        INSERT INTO service_records (
            booking_id,
            vehicle_id,
            service_date,
            service_description,
            service_cost,
            mileage_at_service,
            mechanic_notes
        ) VALUES (
            NEW.id,
            NEW.vehicle_id,
            COALESCE(NEW.confirmed_date, NEW.preferred_date),
            COALESCE(NEW.service_description, 'Service completed'),
            0, -- Cost to be updated by mechanic
            (SELECT current_mileage FROM vehicles WHERE id = NEW.vehicle_id),
            NEW.mechanic_notes
        );
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_create_service_record
    AFTER UPDATE ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION create_service_record_from_booking();

-- Function to create notification on booking status change
CREATE OR REPLACE FUNCTION notify_booking_status_change()
RETURNS TRIGGER AS $$
DECLARE
    notification_title TEXT;
    notification_message TEXT;
    notification_type TEXT;
BEGIN
    IF NEW.status != OLD.status THEN
        CASE NEW.status
            WHEN 'confirmed' THEN
                notification_title := 'Booking Confirmed';
                notification_message := 'Your service booking (' || NEW.booking_reference || ') has been confirmed by the service center.';
                notification_type := 'booking_confirmed';
            WHEN 'vehicle_received' THEN
                notification_title := 'Vehicle Received';
                notification_message := 'Your vehicle has been received for service (' || NEW.booking_reference || ').';
                notification_type := 'vehicle_received';
            WHEN 'in_progress' THEN
                notification_title := 'Service In Progress';
                notification_message := 'Your vehicle service (' || NEW.booking_reference || ') is now in progress.';
                notification_type := 'service_in_progress';
            WHEN 'completed' THEN
                notification_title := 'Service Completed';
                notification_message := 'Your vehicle service (' || NEW.booking_reference || ') has been completed.';
                notification_type := 'service_completed';
            WHEN 'cancelled' THEN
                notification_title := 'Booking Cancelled';
                notification_message := 'Your service booking (' || NEW.booking_reference || ') has been cancelled.';
                notification_type := 'booking_cancelled';
            ELSE
                notification_title := 'Service Update';
                notification_message := 'Your booking (' || NEW.booking_reference || ') status has been updated to ' || NEW.status || '.';
                notification_type := 'system';
        END CASE;

        INSERT INTO notifications (user_id, title, message, type, reference_id)
        VALUES (NEW.user_id, notification_title, notification_message, notification_type, NEW.booking_reference);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_notify_booking_status
    AFTER UPDATE ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION notify_booking_status_change();

-- Function to create notification on new booking
CREATE OR REPLACE FUNCTION notify_new_booking()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO notifications (user_id, title, message, type, reference_id)
    VALUES (
        NEW.user_id,
        'Booking Requested',
        'Your service booking (' || NEW.booking_reference || ') has been submitted and is pending confirmation.',
        'booking_confirmation',
        NEW.booking_reference
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_notify_new_booking
    AFTER INSERT ON bookings
    FOR EACH ROW
    EXECUTE FUNCTION notify_new_booking();

-- Storage bucket policies (run in Supabase Storage settings)
-- Create buckets: 'avatars' and 'vehicle-images'
-- Then run these policies in SQL editor for each bucket:

-- For 'avatars' bucket:
-- CREATE POLICY "Users can upload own avatar" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'avatars' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
-- CREATE POLICY "Users can view own avatar" ON storage.objects FOR SELECT USING (bucket_id = 'avatars' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
-- CREATE POLICY "Users can update own avatar" ON storage.objects FOR UPDATE USING (bucket_id = 'avatars' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
-- CREATE POLICY "Users can delete own avatar" ON storage.objects FOR DELETE USING (bucket_id = 'avatars' AND auth.uid()::TEXT = (storage.foldername(name))[1]);

-- For 'vehicle-images' bucket:
-- CREATE POLICY "Users can upload own vehicle images" ON storage.objects FOR INSERT WITH CHECK (bucket_id = 'vehicle-images' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
-- CREATE POLICY "Users can view own vehicle images" ON storage.objects FOR SELECT USING (bucket_id = 'vehicle-images' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
-- CREATE POLICY "Users can update own vehicle images" ON storage.objects FOR UPDATE USING (bucket_id = 'vehicle-images' AND auth.uid()::TEXT = (storage.foldername(name))[1]);
-- CREATE POLICY "Users can delete own vehicle images" ON storage.objects FOR DELETE USING (bucket_id = 'vehicle-images' AND auth.uid()::TEXT = (storage.foldername(name))[1]);