-- Enable pgcrypto for gen_random_uuid() and crypto helpers.
-- Runs once on first container start (empty data volume).
CREATE EXTENSION IF NOT EXISTS pgcrypto;
