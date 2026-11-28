#!/usr/bin/env bash
set -euo pipefail

# Document Vault and Drive Vault were archived out of public view without deleting
# their source pages or assets. Verify both:
# 1. Archived files remain intact under .archive/
# 2. No public HTML page or public app/icon path exposes either app.

for archived in \
  .archive/holos-document-vault/holos-document-vault.html \
  .archive/holos-document-vault/holos-document-vault.png \
  .archive/holos-document-vault/holos/support/index.html \
  .archive/holos-document-vault/holos/privacy/index.html \
  .archive/holos-document-vault/README.md \
  .archive/holos-drive-vault/holos-drive-vault.html \
  .archive/holos-drive-vault/holos-drive-vault.png \
  .archive/holos-drive-vault/README.md; do
  test -s "$archived" || { printf 'Archived Vault asset missing: %s\n' "$archived" >&2; exit 1; }
done

for removed_public in \
  apps/holos-document-vault.html \
  apps/holos-drive-vault.html \
  icons/holos-document-vault.png \
  icons/holos-drive-vault.png \
  holos; do
  if [ -e "$removed_public" ]; then
    printf 'Archived Vault path is still publicly exposed: %s\n' "$removed_public" >&2
    exit 1
  fi
done

public_html=$(find . \
  -path './.git' -prune -o \
  -path './.archive' -prune -o \
  -type f -name '*.html' -print)

for pattern in 'holos-document-vault' 'holos-drive-vault' 'Document Vault' 'Drive Vault'; do
  if printf '%s\n' "$public_html" | xargs grep -inE "$pattern"; then
    printf 'Unexpected public Document Vault / Drive Vault reference remains: %s\n' "$pattern" >&2
    exit 1
  fi
done

echo 'Document Vault and Drive Vault are archived out of public view and preserved intact.'
