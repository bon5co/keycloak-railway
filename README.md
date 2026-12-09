# keycloak-railway

Keycloak 26 packaged for Railway (image `ghcr.io/bon5co/keycloak-railway:26`, also `:latest`), used by the
[Keycloak (Just Updated)](https://railway.com/deploy) template.

What this wrapper adds over `quay.io/keycloak/keycloak`:

- **Rolling on the 26 line.** Keycloak publishes no `26` tag, so the build resolves the newest
  26.y.z release on quay.io and passes it as `KEYCLOAK_VERSION`; it runs on every push to
  `main` and every Monday 03:00 UTC, and never crosses to a new major on its own.
- **Prebuilt.** `kc.sh build` runs at image build time with the Postgres driver,
  health and metrics baked in, so the container starts with `--optimized`.
- **Refuses to boot without an administrator.** Keycloak exposes no HTTP setup
  route. A deploy started with no admin credentials serves a healthy OIDC
  endpoint that nobody can log into and offers no way to fix it from the
  browser.
- **Derives its own public hostname** from `RAILWAY_PUBLIC_DOMAIN`, with the
  `https://` scheme Keycloak needs to emit correct issuer and redirect URLs
  behind Railway's TLS-terminating edge.
- **Honours the injected `$PORT`**, which is the port Railway's HTTP healthcheck
  dials.

## Variables

| Variable | Default | Meaning |
| --- | --- | --- |
| `KEYCLOAK_ADMIN_USER` | `admin` | Bootstrap administrator username. |
| `KEYCLOAK_ADMIN_PASSWORD` | — | Required. The container exits if it is empty. |
| `KC_DB_URL`, `KC_DB_PASSWORD` | — | Postgres connection. `KC_DB` and `KC_DB_USERNAME` are `postgres` in the image. |

Everything else is stock Keycloak configuration and can be set as usual.
