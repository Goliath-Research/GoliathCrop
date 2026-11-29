#!/usr/bin/env bash
# Install psql/pg_dump from the PGDG apt repo at the given major version.
set -euo pipefail

major="${1:?usage: install_postgresql_client.sh <major-version>}"

sudo apt-get update
sudo apt-get install -y postgresql-common
sudo /usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
sudo apt-get install -y "postgresql-client-${major}"

echo "/usr/lib/postgresql/${major}/bin" >> "${GITHUB_PATH:-/dev/null}"
export PATH="/usr/lib/postgresql/${major}/bin:${PATH}"

psql --version