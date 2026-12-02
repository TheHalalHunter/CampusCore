-- 005: Stellar resource verification columns
ALTER TABLE resources ADD COLUMN IF NOT EXISTS stellar_tx_hash VARCHAR(128) NULL;
ALTER TABLE resources ADD COLUMN IF NOT EXISTS resource_hash VARCHAR(64) NULL;
ALTER TABLE resources ADD COLUMN IF NOT EXISTS stellar_verified_at TIMESTAMPTZ NULL;
