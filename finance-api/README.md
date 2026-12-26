# Personal Finance API

Ruby on Rails 8.1 API backend for the Personal Finance app.

## Requirements

- Ruby 3.4.9 (see `.ruby-version`)
- Bundler 2.6+

On Windows, use a Ruby+Devkit installation. Verify the tools in a new PowerShell window:

```powershell
ruby --version
bundle --version
```

## Setup

Windows PowerShell:

```powershell
bundle install
ruby bin/rails db:prepare
ruby bin/rails db:seed
```

macOS/Linux:

```bash
bundle install
bin/rails db:prepare
bin/rails db:seed
```

Run these commands inside the `finance-api` directory. `db:prepare` creates the SQLite development database when needed and applies pending migrations. `db:seed` loads the demo account and its transactions, budgets, pots, and recurring bills; it is safe to rerun.

## Running the server

Windows PowerShell:

```powershell
ruby bin/rails server
```

macOS/Linux:

```bash
bin/rails server
```

Runs on `http://localhost:3000` by default.

Visit `http://localhost:3000/health` and confirm it displays `ok`, then leave this terminal running while using the frontend. Stop the server with `Ctrl+C`.

On Windows, do not enter `bin/rails` directly in PowerShell. PowerShell may report `Access is denied` or ask which application should open the file. Prefix Rails commands with `ruby`, as shown above.

## Environment variables

| Variable | Description |
|----------|-------------|
| `DATABASE_URL` | PostgreSQL connection string (production only) |
| `RAILS_MASTER_KEY` | Decrypts `config/credentials.yml.enc` in production |

Local development uses SQLite and does not require `DATABASE_URL`. The repository's ignored `config/master.key` is not required for the documented local workflow.

## Running tests

There are no Rails unit tests. All API behaviour is covered by the Playwright E2E suite in `finance-ui/e2e/`.

You can still verify that Rails boots and the database is current:

```powershell
ruby bin/rails db:migrate:status
```

On macOS/Linux, omit the leading `ruby`.

## Windows notes

Ruby may print warnings about optional `vips-heif`, `vips-jxl`, `vips-magick`, `vips-openslide`, or `vips-poppler` modules. They do not prevent this application from booting and can be ignored for normal local development.

## API endpoints

| Method | Path | Auth required | Description |
|--------|------|---------------|-------------|
| POST | `/api/auth/signup` | No | Create account |
| POST | `/api/auth/login` | No | Log in, receive JWT |
| POST | `/api/auth/demo` | No | Log in as demo account |
| GET | `/api/auth/me` | Yes | Current user |
| GET | `/api/transactions` | Yes | List (paginated, filterable) |
| POST | `/api/transactions` | Yes | Create transaction |
| DELETE | `/api/transactions/:id` | Yes | Delete transaction |
| GET | `/api/transactions/recurring` | Yes | List recurring bills |
| GET/POST/PATCH/DELETE | `/api/budgets` | Yes | Budgets CRUD |
| GET/POST/PATCH/DELETE | `/api/pots` | Yes | Pots CRUD |
| PATCH | `/api/pots/:id` | Yes | Add/withdraw money (via `saved_amount`) |
| GET | `/api/overview` | Yes | Dashboard summary |
| GET | `/health` | No | DB connectivity check |

## Moving production to Neon Free

Keep the Supabase project and its credentials until the new deployment has been verified. Database exports contain password digests and private financial data. Store them in a secure location outside this repository.

1. In Supabase, resume the project if needed. Record its PostgreSQL version and obtain its direct connection details. Take a PostgreSQL custom-format backup with `pg_dump` and retain it securely. Do not print credentials in logs or commit the backup. Check the backup by restoring it into a separate temporary database.
2. In Neon, create a Free project in a region near Render. Select a compatible PostgreSQL version. Copy both the pooled and direct connection strings securely. Keep SSL enabled.
3. Restore the application schema and records from the backup to the new empty Neon database using `pg_restore` and the direct connection. Scope the export to the Rails application tables and Rails migration metadata after checking the source schema. Avoid restoring Supabase-managed schemas, roles, or ownership. Preserve sequence state. Do not run seeds over imported data.
4. Compare table counts, user IDs, demo status, foreign keys, sequence values, timestamps, and per-user financial totals. Test login with an existing account and the demo account against an isolated staging deployment before changing production. Keep the existing Rails secret key so existing JWTs remain valid.
5. Before cutover, pause application writes and take a final consistent backup. Restore it into a fresh empty Neon target, repeat the checks, and verify migration status using the direct connection. Run pending Rails migrations once before routing traffic. Do not use `db:reset` or `db:seed:replant` on production data.
6. In Render, record the current deployment and `DATABASE_URL` securely. Set `DATABASE_URL` to the Neon pooled connection string and retain the existing Rails secret and master key. Remove `SOLID_QUEUE_IN_PUMA` if set. Set the Render health check to `/up` so routine checks do not query Neon. Deploy this branch only after approving the cutover.
7. Verify `/health`, existing login, demo login and read-only enforcement, registration, cross-user isolation, budgets, pots, transactions, and overview totals. Restart and redeploy Render and verify the same records persist. Check Neon usage and that the compute scales down while idle.
8. If verification fails before writes resume, restore Render's previous deployment and Supabase `DATABASE_URL`. Once Neon has accepted writes, preserve and reconcile those changes before switching back. Keep Supabase intact until the migration is verified.

Neon Free has usage limits and a short restore window. Maintain a secure backup appropriate for the data. Future enhancements include stronger monetary input validation, concurrent pot update protection, deterministic pagination, and additional database constraints.
