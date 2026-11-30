#!/bin/sh
# Returns every service to its initial data set.
# Deletes all data volumes: directory, MySQL, PostgreSQL, uploaded files.
set -e
cd "$(dirname "$0")"
docker compose down -v
docker compose up -d --build
