#!/bin/bash
# Преобразует DATABASE_URL (postgres://user:pass@host:port/db) в параметры Spring.
set -eu

if [ -n "${DATABASE_URL:-}" ] && [ -z "${SPRING_DATASOURCE_URL:-}" ]; then
  raw="${DATABASE_URL#postgres://}"
  raw="${raw#postgresql://}"
  userpass="${raw%%@*}"
  hostpath="${raw#*@}"
  hostpath="${hostpath%%\?*}"
  user="${userpass%%:*}"
  pass="${userpass#*:}"
  # Простейшее percent-decoding пароля из connection string.
  pass=$(printf '%b' "${pass//%/\\x}")
  export SPRING_DATASOURCE_URL="jdbc:postgresql://${hostpath}?sslmode=require"
  export SPRING_DATASOURCE_USERNAME="$user"
  export SPRING_DATASOURCE_PASSWORD="$pass"
fi

# spring.backgroundpreinitializer ускоряет первую отдачу после подъёма на слабом тарифе.
exec java ${JAVA_OPTS:-} \
  -Dspring.backgroundpreinitializer.ignore=false \
  -jar /app/app.jar
