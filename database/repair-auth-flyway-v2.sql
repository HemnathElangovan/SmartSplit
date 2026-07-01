-- Repair auth-service Flyway after a failed V2 migration.
-- Safe to run multiple times; does not delete user data.
USE smartsplit_auth;

DELETE FROM flyway_schema_history
WHERE version = '2'
  AND success = 0;
