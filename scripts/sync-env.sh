#!/bin/sh
# Create .env from .env.example, or add the settings a newer .env.example has
# and an existing .env lacks. Values already in .env are never changed.
set -u

if [ ! -f .env ]; then
  cp .env.example .env
  echo "Created .env from .env.example."
  exit 0
fi

grep -E '^[A-Z0-9_]+=' .env.example | while IFS= read -r line; do
  key=${line%%=*}
  if ! grep -q "^$key=" .env; then
    printf '%s\n' "$line" >> .env
    echo "Added $key to .env (default from .env.example)."
  fi
done
