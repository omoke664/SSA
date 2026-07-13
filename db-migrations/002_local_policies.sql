-- Drop the failed Supabase policies (if they partially exist)
DROP POLICY IF EXISTS "Farmers can view own data" ON farmers;
DROP POLICY IF EXISTS "Service role can manage all" ON farmers;

-- Create simple local-dev policies that allow all access for testing
CREATE POLICY "local_dev_allow_all" ON farmers FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "local_dev_allow_all" ON soil_readings FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "local_dev_allow_all" ON iot_telemetry FOR ALL USING (true) WITH CHECK (true);