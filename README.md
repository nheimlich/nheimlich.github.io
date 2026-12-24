# nhlabs.org

Static single-page site deployed directly via Cloudflare Pages (no build step, no JS, no dependencies). Also hosts the public OIDC discovery and JWKS documents under `/oidc` for Kubernetes Workload Identity Federation (GCP).

## Cloudflare Pages Settings

- **Framework preset:** None
- **Build command:** *(empty)*
- **Build output directory:** `src`

## Local Preview

```sh
python3 -m http.server 8080 --directory src
```

## Structure

- `src/index.html`, `src/css/styles.css` — Single static dark-mode page.
- `src/oidc/` — Public OIDC discovery + JWKS synced from `homelab/oidc/`.
- `src/_headers` — Cloudflare Pages headers (`application/json` for `/oidc/*` + security headers).
- `tofu/` — OpenTofu config for GitHub repo settings and branch ruleset (state in `.ic_state/website/`).
