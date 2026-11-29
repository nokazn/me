default:
  @just --list

dev:
  pnpm run dev

dev-web:
  pnpm --filter @nokazn.me/web run dev

dev-worker:
  pnpm --filter @nokazn.me/worker run dev

check:
  pnpm run check
  cargo check

fmt check="":
  if [[ "{{check}}" == "--check" ]]; then \
    just fmt-rust --check; \
    just fmt-nix --check; \
    just fmt-oxfmt --check; \
  else \
    just fmt-rust; \
    just fmt-nix; \
    just fmt-oxfmt; \
  fi

fmt-rust *flags:
  cargo fmt {{flags}}

fmt-nix *flags:
  find . -type f -iname '*.nix' |  grep -v 'node_modules' | xargs nixpkgs-fmt {{flags}}

fmt-oxfmt *flags:
  pnpm exec oxfmt {{flags}}

fix:
  pnpm run fix
  cargo fix

test:
  pnpm run test
  cargo test

build:
  pnpm run build
  cargo build

preview: build
  pnpm run preview

deploy:
  pnpm run deploy

update: update-flake update-npm

update-flake:
  nix flake update

update-npm:
  pnpm update

# Get Spotify refresh token via OAuth (requires CLIENT_ID and CLIENT_SECRET)
spotify-token client_id="" client_secret="":
  bun scripts/get-spotify-token.mts "{{client_id}}" "{{client_secret}}"

# Put SPOTIFY_* in packages/worker/.dev.vars to the production Worker as secrets
worker-secrets:
  #!/usr/bin/env bash
  set -euo pipefail
  cd packages/worker
  while IFS= read -r line; do
    key="${line%%=*}"
    value="${line#*=}"
    if [[ -z "${value}" ]]; then
      echo "${key} is empty in .dev.vars" >&2
      exit 1
    fi
    printf '%s' "${value}" | pnpm exec wrangler secret put "${key}"
  done < <(grep '^SPOTIFY_' .dev.vars)
