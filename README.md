## nhlabs.org

Static single-page site deployed via Cloudflare Pages (no build step, no JS, no dependencies). Also hosts the public OIDC discovery and JWKS documents under `/oidc` for Kubernetes Workload Identity Federation (GCP).

**Directory Structure:**
```sh
├── src/
│   ├── index.html                    # Single dark-mode page
│   ├── css/styles.css                # Minimal stylesheet
│   ├── _headers                      # Cloudflare Pages headers (/oidc JSON + security)
│   └── oidc/                         # Public OIDC discovery + JWKS (synced from homelab)
└── tofu/
    ├── main.tf                       # GitHub repo/ruleset, CF Pages, Email Routing, dev DNS
    └── run.sh                        # Ephemeral 15m scoped CF token wrapper for OpenTofu
```

**Local Preview:**
```sh
python3 -m http.server 8080 --directory src
```

**Infrastructure (OpenTofu):**
Auth uses `gh` for GitHub and a temporary 15-minute scoped token created/deleted via `cf` CLI:
```sh
./tofu/run.sh           # plan
./tofu/run.sh apply     # apply
```

**Managed in `tofu/main.tf`:**
- **GitHub:** `nheimlich.github.io` settings (squash-only, signed commits, secret scanning) + `main` ruleset.
- **Cloudflare Pages:** `nhlabs-org` (`build_command = ""`, `destination_dir = "src"`), custom domains `nhlabs.org` & `www.nhlabs.org`.
- **Cloudflare Email Routing:** `nolan@nhlabs.org` forwarding rule.
- **Cloudflare DNS:** `dev.nhlabs.org` & `*.dev.nhlabs.org` (`192.168.64.2`, local `apple/container` dev cluster).
