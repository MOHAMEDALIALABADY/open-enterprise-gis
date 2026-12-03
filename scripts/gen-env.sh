#!/bin/sh
# Creates .env from .env.example and replaces every CHANGE_ME placeholder with a random value.
# Refuses to overwrite an existing .env, so passwords already in use are never replaced by accident.
set -eu
cd "$(dirname "$0")/.."

if [ -e .env ]; then
  echo ".env already exists, so nothing was changed."
  echo "To start over, move it aside first (mv .env .env.old) and run make env again."
  exit 1
fi

random_secret() {
  openssl rand -hex 24 2>/dev/null || python3 -c 'import secrets; print(secrets.token_hex(24))'
}

umask 077
while IFS= read -r line; do
  case "$line" in
    *=CHANGE_ME*)
      key=${line%%=*}
      printf '%s=%s\n' "$key" "$(random_secret)"
      ;;
    *)
      printf '%s\n' "$line"
      ;;
  esac
done < .env.example > .env

echo "Created .env with new random passwords (file permissions: owner only)."
echo "Keep .env private. It is listed in .gitignore and must never be committed."
