CREATE DATABASE IF NOT EXISTS smartsplit_auth;
CREATE DATABASE IF NOT EXISTS smartsplit_friends;
CREATE DATABASE IF NOT EXISTS smartsplit_groups;
CREATE DATABASE IF NOT EXISTS smartsplit_shops;
CREATE DATABASE IF NOT EXISTS smartsplit_expenses;
CREATE DATABASE IF NOT EXISTS smartsplit_settlements;
CREATE DATABASE IF NOT EXISTS smartsplit_payments;

GRANT ALL PRIVILEGES ON smartsplit_auth.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_friends.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_groups.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_shops.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_expenses.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_settlements.* TO 'smartsplit'@'%';
GRANT ALL PRIVILEGES ON smartsplit_payments.* TO 'smartsplit'@'%';
FLUSH PRIVILEGES;
