-- Add username column (idempotent for partial/failed prior runs)
SET @username_column_exists = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'users'
      AND COLUMN_NAME = 'username'
);

SET @add_username_column_sql = IF(
    @username_column_exists = 0,
    'ALTER TABLE users ADD COLUMN username VARCHAR(50) NULL AFTER email',
    'SELECT 1'
);
PREPARE add_username_column_stmt FROM @add_username_column_sql;
EXECUTE add_username_column_stmt;
DEALLOCATE PREPARE add_username_column_stmt;

UPDATE users
SET username = LOWER(
        REGEXP_REPLACE(
                SUBSTRING_INDEX(email, '@', 1),
                '[^a-z0-9]',
                ''
        )
    )
WHERE username IS NULL;

UPDATE users
SET username = CONCAT('user_', SUBSTRING(REPLACE(id, '-', ''), 1, 12))
WHERE username IS NULL OR username = '';

UPDATE users u
    INNER JOIN (
        SELECT username, MIN(id) AS keep_id
        FROM users
        WHERE username IS NOT NULL
        GROUP BY username
        HAVING COUNT(*) > 1
    ) dup ON u.username = dup.username AND u.id <> dup.keep_id
SET u.username = CONCAT(LEFT(u.username, 40), '_', SUBSTRING(REPLACE(u.id, '-', ''), 1, 6));

SET @username_index_exists = (
    SELECT COUNT(*)
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'users'
      AND INDEX_NAME = 'uk_users_username'
);

SET @create_username_index_sql = IF(
    @username_index_exists = 0,
    'CREATE UNIQUE INDEX uk_users_username ON users(username)',
    'SELECT 1'
);
PREPARE create_username_index_stmt FROM @create_username_index_sql;
EXECUTE create_username_index_stmt;
DEALLOCATE PREPARE create_username_index_stmt;
