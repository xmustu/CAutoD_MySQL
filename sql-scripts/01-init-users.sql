-- CAutoD Database User Setup
-- This script sets up users for the CAutoD system

-- Create users and grant privileges
CREATE USER IF NOT EXISTS 'lwx'@'%' IDENTIFIED BY 'i4AIi4AI';
GRANT ALL PRIVILEGES ON `CAutoD`.* TO 'lwx'@'%';

-- Create a read-only user for monitoring
CREATE USER IF NOT EXISTS 'readonly_user'@'%' IDENTIFIED BY 'readonly_password123';
GRANT SELECT ON `CAutoD`.* TO 'readonly_user'@'%';

-- Create backup user with necessary privileges
CREATE USER IF NOT EXISTS 'backup_user'@'%' IDENTIFIED BY 'backup_password123';
GRANT SELECT, LOCK TABLES, SHOW VIEW, EVENT, TRIGGER ON `CAutoD`.* TO 'backup_user'@'%';
GRANT RELOAD, PROCESS ON *.* TO 'backup_user'@'%';

-- Flush privileges to ensure all changes take effect
FLUSH PRIVILEGES;