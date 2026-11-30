#!/bin/bash
# Platform databases: Exercise Logistics Portal (elp) and Single Sign-On (sso).
set -e

psql -v ON_ERROR_STOP=1 -U postgres <<SQL
CREATE USER elp WITH PASSWORD '${ELP_DB_PASSWORD}';
CREATE DATABASE elp OWNER elp;
CREATE USER sso WITH PASSWORD '${SSO_DB_PASSWORD}';
CREATE DATABASE sso OWNER sso;
SQL

psql -v ON_ERROR_STOP=1 -U elp -d elp -f /docker-entrypoint-initdb.d/elp/schema.sql
psql -v ON_ERROR_STOP=1 -U elp -d elp -f /docker-entrypoint-initdb.d/elp/seed.sql
