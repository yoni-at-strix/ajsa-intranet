#!/bin/bash
# Creates the application schemas and their accounts.
set -e

mysql -uroot -p"${MYSQL_ROOT_PASSWORD}" <<SQL
CREATE DATABASE IF NOT EXISTS cdtr  CHARACTER SET utf8 COLLATE utf8_general_ci;
CREATE DATABASE IF NOT EXISTS sasid CHARACTER SET utf8 COLLATE utf8_general_ci;

CREATE USER IF NOT EXISTS 'cdtr'@'%'  IDENTIFIED BY '${CDTR_DB_PASSWORD}';
CREATE USER IF NOT EXISTS 'sasid'@'%' IDENTIFIED BY '${SASID_DB_PASSWORD}';

GRANT ALL PRIVILEGES ON cdtr.*  TO 'cdtr'@'%';
GRANT ALL PRIVILEGES ON sasid.* TO 'sasid'@'%';
FLUSH PRIVILEGES;
SQL
