-- ============================================
-- TAILORING MANAGEMENT APP - INITIAL SCHEMA
-- ============================================
-- Production-ready schema with RLS policies
-- All tables enforce user-based multi-tenancy

-- ============================================
-- PROFILES TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT,
  phone TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_profiles_id ON profiles(id);

ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Profile owner access"
ON profiles
FOR ALL
USING (id = auth.uid());

-- ============================================
-- CUSTOMERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS customers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  phone TEXT NOT NULL,
  joined_date DATE DEFAULT CURRENT_DATE,
  remarks TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_customers_user_id ON customers(user_id);
CREATE INDEX IF NOT EXISTS idx_customers_name ON customers(name);
CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(phone);

ALTER TABLE customers ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User customers only"
ON customers
FOR ALL
USING (user_id = auth.uid());

-- ============================================
-- MEASUREMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS measurements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  measurement_type TEXT NOT NULL CHECK (
    measurement_type IN ('ALL', 'CHUDI', 'BLOUSE', 'MAXI')
  ),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_measurements_user ON measurements(user_id);
CREATE INDEX IF NOT EXISTS idx_measurements_customer ON measurements(customer_id);
CREATE INDEX IF NOT EXISTS idx_measurements_type ON measurements(measurement_type);

ALTER TABLE measurements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User measurements only"
ON measurements
FOR ALL
USING (user_id = auth.uid());

-- ============================================
-- CHUDI MEASUREMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS chudi_measurements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  measurement_id UUID NOT NULL REFERENCES measurements(id) ON DELETE CASCADE,
  -- Top measurements
  top_length DOUBLE PRECISION,
  chest DOUBLE PRECISION,
  hip DOUBLE PRECISION,
  waist DOUBLE PRECISION,
  sleeve_length DOUBLE PRECISION,
  arm_hole DOUBLE PRECISION,
  cap_height DOUBLE PRECISION,
  front_neck DOUBLE PRECISION,
  back_neck DOUBLE PRECISION,
  shoulder DOUBLE PRECISION,
  -- Pant measurements
  pant_length DOUBLE PRECISION,
  pant_waist DOUBLE PRECISION,
  pant_bottom_round DOUBLE PRECISION,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_chudi_measurement_id ON chudi_measurements(measurement_id);

ALTER TABLE chudi_measurements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Chudi measurements access via measurement"
ON chudi_measurements
FOR ALL
USING (
  EXISTS (
    SELECT 1 FROM measurements m
    WHERE m.id = chudi_measurements.measurement_id
    AND m.user_id = auth.uid()
  )
);

-- ============================================
-- BLOUSE MEASUREMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS blouse_measurements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  measurement_id UUID NOT NULL REFERENCES measurements(id) ON DELETE CASCADE,
  height DOUBLE PRECISION,
  chest DOUBLE PRECISION,
  hip DOUBLE PRECISION,
  sleeve_length DOUBLE PRECISION,
  arm_hole DOUBLE PRECISION,
  bottom_round DOUBLE PRECISION,
  cap_height DOUBLE PRECISION,
  neck_front DOUBLE PRECISION,
  neck_back DOUBLE PRECISION,
  neck_width DOUBLE PRECISION,
  shoulder DOUBLE PRECISION,
  front_length DOUBLE PRECISION,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_blouse_measurement_id ON blouse_measurements(measurement_id);

ALTER TABLE blouse_measurements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Blouse measurements access via measurement"
ON blouse_measurements
FOR ALL
USING (
  EXISTS (
    SELECT 1 FROM measurements m
    WHERE m.id = blouse_measurements.measurement_id
    AND m.user_id = auth.uid()
  )
);

-- ============================================
-- MAXI MEASUREMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS maxi_measurements (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  measurement_id UUID NOT NULL REFERENCES measurements(id) ON DELETE CASCADE,
  full_height DOUBLE PRECISION,
  top_length DOUBLE PRECISION,
  chest DOUBLE PRECISION,
  hip DOUBLE PRECISION,
  waist DOUBLE PRECISION,
  sleeve_length DOUBLE PRECISION,
  arm_hole DOUBLE PRECISION,
  bottom_round DOUBLE PRECISION,
  cap_height DOUBLE PRECISION,
  front_neck DOUBLE PRECISION,
  back_neck DOUBLE PRECISION,
  neck_width DOUBLE PRECISION,
  shoulder DOUBLE PRECISION,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_maxi_measurement_id ON maxi_measurements(measurement_id);

ALTER TABLE maxi_measurements ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Maxi measurements access via measurement"
ON maxi_measurements
FOR ALL
USING (
  EXISTS (
    SELECT 1 FROM measurements m
    WHERE m.id = maxi_measurements.measurement_id
    AND m.user_id = auth.uid()
  )
);

-- ============================================
-- ORDERS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  order_date DATE DEFAULT CURRENT_DATE,
  delivery_date DATE,
  status TEXT CHECK (status IN ('IN_PROGRESS', 'COMPLETED')) DEFAULT 'IN_PROGRESS',
  remarks TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_orders_user ON orders(user_id);
CREATE INDEX IF NOT EXISTS idx_orders_customer ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_date ON orders(order_date);

ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User orders only"
ON orders
FOR ALL
USING (user_id = auth.uid());

-- ============================================
-- PAYMENTS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS payments (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  order_id UUID REFERENCES orders(id) ON DELETE CASCADE,
  customer_id UUID NOT NULL REFERENCES customers(id) ON DELETE CASCADE,
  amount DOUBLE PRECISION NOT NULL CHECK (amount > 0),
  payment_mode TEXT CHECK (payment_mode IN ('CASH', 'UPI')) NOT NULL,
  payment_date DATE DEFAULT CURRENT_DATE,
  is_received BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_payments_user ON payments(user_id);
CREATE INDEX IF NOT EXISTS idx_payments_order ON payments(order_id);
CREATE INDEX IF NOT EXISTS idx_payments_customer ON payments(customer_id);
CREATE INDEX IF NOT EXISTS idx_payments_date ON payments(payment_date);
CREATE INDEX IF NOT EXISTS idx_payments_received ON payments(is_received);

ALTER TABLE payments ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User payments only"
ON payments
FOR ALL
USING (user_id = auth.uid());

-- ============================================
-- SETTINGS TABLE
-- ============================================
CREATE TABLE IF NOT EXISTS settings (
  user_id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  dark_mode BOOLEAN DEFAULT false,
  primary_color TEXT,
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_settings_user ON settings(user_id);

ALTER TABLE settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "User settings only"
ON settings
FOR ALL
USING (user_id = auth.uid());

-- ============================================
-- SQL VIEWS FOR REPORTS
-- ============================================

-- Order Summary View
CREATE OR REPLACE VIEW v_order_summary AS
SELECT
  user_id,
  COUNT(*) AS total_orders,
  COUNT(*) FILTER (WHERE status = 'COMPLETED') AS delivered_orders,
  COUNT(*) FILTER (WHERE status = 'IN_PROGRESS') AS in_progress_orders
FROM orders
GROUP BY user_id;

-- Payment Summary View
CREATE OR REPLACE VIEW v_payment_summary AS
SELECT
  user_id,
  COALESCE(SUM(amount) FILTER (WHERE is_received = true), 0) AS total_received,
  COALESCE(SUM(amount) FILTER (WHERE is_received = false), 0) AS total_pending
FROM payments
GROUP BY user_id;

-- Customer Report View
CREATE OR REPLACE VIEW v_customer_report AS
SELECT
  c.id AS customer_id,
  c.user_id,
  c.name,
  c.phone,  
  c.joined_date,
  COUNT(DISTINCT o.id) AS total_orders,
  COUNT(DISTINCT o.id) FILTER (WHERE o.status = 'COMPLETED') AS completed_orders,
  COUNT(DISTINCT o.id) FILTER (WHERE o.status = 'IN_PROGRESS') AS in_progress_orders,
  COALESCE(SUM(p.amount) FILTER (WHERE p.is_received = true), 0) AS received_amount,
  COALESCE(SUM(p.amount) FILTER (WHERE p.is_received = false), 0) AS pending_amount
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
LEFT JOIN payments p ON p.customer_id = c.id
GROUP BY c.id, c.user_id, c.name, c.phone, c.joined_date;

-- Date-wise Payment Report View
CREATE OR REPLACE VIEW v_date_payment_report AS
SELECT
  user_id,
  payment_date,
  payment_mode,
  COUNT(*) AS payment_count,
  SUM(amount) FILTER (WHERE is_received = true) AS received_amount,
  SUM(amount) FILTER (WHERE is_received = false) AS pending_amount,
  SUM(amount) AS total_amount
FROM payments
GROUP BY user_id, payment_date, payment_mode;

-- Customer-wise Delivery Summary View
CREATE OR REPLACE VIEW v_customer_delivery_summary AS
SELECT
  c.id AS customer_id,
  c.user_id,
  c.name,
  o.delivery_date,
  COUNT(*) AS orders_count,
  SUM(CASE WHEN o.status = 'COMPLETED' THEN 1 ELSE 0 END) AS delivered_count
FROM customers c
INNER JOIN orders o ON o.customer_id = c.id
WHERE o.delivery_date IS NOT NULL
GROUP BY c.id, c.user_id, c.name, o.delivery_date;

-- ============================================
-- FUNCTIONS FOR UPDATED_AT TRIGGERS
-- ============================================
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Add triggers for updated_at
CREATE TRIGGER update_customers_updated_at
  BEFORE UPDATE ON customers
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_measurements_updated_at
  BEFORE UPDATE ON measurements
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_chudi_measurements_updated_at
  BEFORE UPDATE ON chudi_measurements
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_blouse_measurements_updated_at
  BEFORE UPDATE ON blouse_measurements
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_maxi_measurements_updated_at
  BEFORE UPDATE ON maxi_measurements
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_orders_updated_at
  BEFORE UPDATE ON orders
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

