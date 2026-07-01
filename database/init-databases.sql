CREATE DATABASE IF NOT EXISTS smartsplit_auth;
CREATE DATABASE IF NOT EXISTS smartsplit_friends;
CREATE DATABASE IF NOT EXISTS smartsplit_groups;
CREATE DATABASE IF NOT EXISTS smartsplit_shops;
CREATE DATABASE IF NOT EXISTS smartsplit_expenses;

GRANT ALL PRIVILEGES ON smartsplit_auth.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_friends.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_groups.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_shops.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_expenses.* TO 'smartsplit'@'%';
FLUSH PRIVILEGES;
