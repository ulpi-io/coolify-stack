# Runway deployment

Source: https://github.com/CiprianSpiridon/runway-platform (private), pinned to `c198eb3de375b62110961b8c113043f4f2f7851b`.

- Web: https://www.opengrowth.fyi (port 3130)
- Root: https://opengrowth.fyi redirects permanently to https://www.opengrowth.fyi, preserving paths and queries.
- API: https://api.opengrowth.fyi (port 4130)
- Database: shared PostgreSQL, dedicated `runway` database; `runway_owner` owns migrations/imports, `runway` has runtime table and sequence privileges without schema creation.
- Coolify project/resource: Runway / Runway Stack.

Generate secrets with `platforms/runway/generate-env.sh --output /secure/path/runway.env`. Provision the two dedicated database roles and database before first deployment; retain these credentials for subsequent deployments. Runtime credentials must not be database owners. Grant runtime DML on the owner role's default tables and usage on its default sequences before migration.

The Compose dependency chain runs migrations, imports the catalog, starts the API after a successful import, then starts web after API readiness succeeds. Catalog CSVs are not bundled in the images. Stage the supplied dated CSVs under `/data/runway/catalog` with `Pitch Decks/INDEX.csv`; the bootstrap job alone mounts these inputs. Put approved PDFs under `/data/runway/media` and the reviewed map at `/data/runway/deck-map.json`. Uploading private source inputs requires explicit authorization.

Create only this resource:

```sh
scripts/create-resources.sh --apply --only runway --env-file /secure/path/runway.env --ssh-key ~/.ssh/id_ed25519_digitalocean
scripts/deploy-resources.sh --apply --only runway --ssh-key ~/.ssh/id_ed25519_digitalocean
```

The API's `/healthz` and `/readyz` probes are public. Other API paths retain the application's service-token requirement; the web gateway supplies the token through the private Docker network.

Email sign-in requires a production `RUNWAY_SMTP_URL` and verified `RUNWAY_EMAIL_FROM`. OAuth, jobs, and MCP remain unconfigured until their corresponding credentials/source prerequisites are supplied. Catalog indexing is enabled for the requested public deployment. PDFs retain verified-map checks in the API.

## GoDaddy DNS

Replace the existing parked apex A records with `A @ 68.183.135.86`, replace the existing `www` CNAME with `A www 68.183.135.86`, and add `A api 68.183.135.86`, all with TTL 600 seconds. Do not change mail records. HTTPS issuance requires all three names to resolve to this server. Coolify handles the permanent root-to-www redirect; GoDaddy forwarding is unnecessary.
