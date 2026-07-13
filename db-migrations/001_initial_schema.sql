-- ==========================================
-- SoilSync AI: Initial Database Schema
-- ==========================================

-- 1. Enable PostGIS Extension for Spatial-Temporal Management
CREATE EXTENSION IF NOT EXISTS postgis;

-- ==========================================
-- 2. Core Tables
-- ==========================================

-- Farmers Table (Links App Users and USSD Users)
CREATE TABLE farmers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_number VARCHAR(15) UNIQUE NOT NULL, -- E.g., +2547XXXXXXXX
    full_name VARCHAR(100),
    location GEOMETRY(Point, 4326), -- WGS84 Lat/Lon
    county VARCHAR(50),
    primary_crop VARCHAR(50),
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Soil Readings Table (Historical KALRO Data + Manual Field Tests)
CREATE TABLE soil_readings (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    farmer_id UUID REFERENCES farmers(id) ON DELETE SET NULL, -- Nullable for historical KALRO data
    location GEOMETRY(Point, 4326) NOT NULL,
    -- Chemical Properties (KALRO Data)
    ph NUMERIC(4,2),
    nitrogen NUMERIC(8,2), -- mg/kg
    phosphorus NUMERIC(8,2), -- mg/kg
    potassium NUMERIC(8,2), -- mg/kg
    organic_carbon NUMERIC(6,2), -- %
    -- Metadata
    reading_date DATE NOT NULL,
    data_source VARCHAR(20) DEFAULT 'manual', -- 'kalro', 'manual', 'iot'
    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- IoT Telemetry Table (Real-time Sensor Data from ThingsBoard)
CREATE TABLE iot_telemetry (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    device_id VARCHAR(50) NOT NULL,
    farmer_id UUID REFERENCES farmers(id) ON DELETE CASCADE,
    location GEOMETRY(Point, 4326),
    -- Sensor Metrics
    soil_ph NUMERIC(4,2),
    soil_moisture NUMERIC(5,2), -- %
    salinity NUMERIC(6,2), -- dS/m
    -- Timestamp
    recorded_at TIMESTAMPTZ NOT NULL
);

-- USSD Sessions Table (State Machine Tracking for Africa's Talking)
CREATE TABLE ussd_sessions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    phone_number VARCHAR(15) NOT NULL,
    session_state VARCHAR(50) NOT NULL DEFAULT 'start', -- e.g., 'language_select', 'main_menu', 'recommendation'
    session_data JSONB, -- Stores temporary context (e.g., selected county, crop)
    last_interaction TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- ==========================================
-- 3. Spatial Indexes (Crucial for PostGIS Performance)
-- ==========================================
CREATE INDEX idx_farmers_location ON farmers USING GIST (location);
CREATE INDEX idx_soil_readings_location ON soil_readings USING GIST (location);
CREATE INDEX idx_iot_telemetry_location ON iot_telemetry USING GIST (location);

-- Time-series Indexes for fast querying
CREATE INDEX idx_soil_readings_date ON soil_readings (reading_date);
CREATE INDEX idx_iot_telemetry_recorded_at ON iot_telemetry (recorded_at DESC);
CREATE INDEX idx_ussd_sessions_phone ON ussd_sessions (phone_number);

-- ==========================================
-- 4. Supabase Row-Level Security (RLS) Setup
-- (These policies will activate when deployed to Supabase)
-- ==========================================
ALTER TABLE farmers ENABLE ROW LEVEL SECURITY;
ALTER TABLE soil_readings ENABLE ROW LEVEL SECURITY;
ALTER TABLE iot_telemetry ENABLE ROW LEVEL SECURITY;

-- Example Policy: Farmers can only see their own data
CREATE POLICY "Farmers can view own data" ON farmers
    FOR SELECT USING (auth.jwt() ->> 'phone_number' = phone_number);

CREATE POLICY "Service role can manage all" ON farmers
    FOR ALL USING (auth.jwt() ->> 'role' = 'service_role');