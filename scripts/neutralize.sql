-- Neutralize a RESTORED TEST COPY of an Odoo database so it cannot
-- email customers or run real scheduled jobs.
-- NEVER run this on your production database.
-- Usage: psql -d <test_db> -f neutralize.sql
-- Newer Odoo versions also offer: odoo-bin neutralize -d <test_db>

DO $$
BEGIN
  IF to_regclass('public.ir_mail_server') IS NOT NULL THEN
    UPDATE ir_mail_server SET active = false;
  END IF;
  IF to_regclass('public.fetchmail_server') IS NOT NULL THEN
    UPDATE fetchmail_server SET active = false;
  END IF;
  IF to_regclass('public.ir_cron') IS NOT NULL THEN
    UPDATE ir_cron SET active = false;
  END IF;
  -- Give the copy its own identity so it never clashes with production
  UPDATE ir_config_parameter SET value = 'http://localhost:8069' WHERE key = 'web.base.url';
  DELETE FROM ir_config_parameter
   WHERE key IN ('database.enterprise_code', 'database.expiration_date', 'database.expiration_reason');
  UPDATE ir_config_parameter SET value = uuid_in(md5(random()::text || clock_timestamp()::text)::cstring)::text
   WHERE key = 'database.uuid';
END $$;
