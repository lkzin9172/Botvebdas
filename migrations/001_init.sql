CREATE TABLE IF NOT EXISTS licenses (
  id BIGSERIAL PRIMARY KEY,
  key_hash TEXT UNIQUE NOT NULL,
  key_hint TEXT NOT NULL,
  duration_seconds BIGINT NOT NULL,
  status TEXT NOT NULL DEFAULT 'available' CHECK (status IN ('available','active','disabled','expired','deleted')),
  discord_user_id TEXT UNIQUE,
  activated_at TIMESTAMPTZ,
  expires_at TIMESTAMPTZ,
  created_by TEXT NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS license_events (
  id BIGSERIAL PRIMARY KEY, license_id BIGINT REFERENCES licenses(id),
  actor_id TEXT NOT NULL, event TEXT NOT NULL, details JSONB NOT NULL DEFAULT '{}',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS guild_settings (
  guild_id TEXT PRIMARY KEY, config JSONB NOT NULL DEFAULT '{}', updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS products (
  id BIGSERIAL PRIMARY KEY, guild_id TEXT NOT NULL, name TEXT NOT NULL, description TEXT DEFAULT '',
  category TEXT DEFAULT 'Geral', image_url TEXT, active BOOLEAN NOT NULL DEFAULT TRUE,
  created_by TEXT NOT NULL, created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS product_options (
  id BIGSERIAL PRIMARY KEY, product_id BIGINT REFERENCES products(id) ON DELETE CASCADE,
  label TEXT NOT NULL, price_cents INTEGER NOT NULL CHECK (price_cents >= 0),
  stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0), delivery_items JSONB NOT NULL DEFAULT '[]',
  UNIQUE(product_id,label)
);
CREATE TABLE IF NOT EXISTS customers (
  id BIGSERIAL PRIMARY KEY, guild_id TEXT NOT NULL, discord_user_id TEXT NOT NULL,
  username TEXT, created_at TIMESTAMPTZ DEFAULT NOW(), UNIQUE(guild_id,discord_user_id)
);
CREATE TABLE IF NOT EXISTS orders (
  id BIGSERIAL PRIMARY KEY, guild_id TEXT NOT NULL, customer_id BIGINT REFERENCES customers(id),
  discord_user_id TEXT NOT NULL, product_id BIGINT REFERENCES products(id),
  option_id BIGINT REFERENCES product_options(id), product_name TEXT NOT NULL,
  option_name TEXT NOT NULL, amount_cents INTEGER NOT NULL, status TEXT NOT NULL DEFAULT 'pending',
  ticket_channel_id TEXT, created_at TIMESTAMPTZ DEFAULT NOW(), paid_at TIMESTAMPTZ
);
CREATE TABLE IF NOT EXISTS payments (
  id BIGSERIAL PRIMARY KEY, order_id BIGINT NOT NULL REFERENCES orders(id),
  provider TEXT NOT NULL DEFAULT 'mercadopago', provider_payment_id TEXT UNIQUE,
  status TEXT NOT NULL DEFAULT 'pending', payment_method TEXT,
  pix_copy_paste TEXT, pix_qr_base64 TEXT, checkout_url TEXT,
  raw JSONB NOT NULL DEFAULT '{}', created_at TIMESTAMPTZ DEFAULT NOW(), updated_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE TABLE IF NOT EXISTS admin_logs (
  id BIGSERIAL PRIMARY KEY, guild_id TEXT, actor_id TEXT NOT NULL, action TEXT NOT NULL,
  details JSONB NOT NULL DEFAULT '{}', created_at TIMESTAMPTZ DEFAULT NOW()
);
CREATE INDEX IF NOT EXISTS idx_orders_guild_created ON orders(guild_id,created_at DESC);
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_licenses_expiry ON licenses(expires_at) WHERE status='active';
