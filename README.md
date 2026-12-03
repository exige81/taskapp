# taskapp

A small, single-page to-do list with a hand-drawn look. Sign in, add tasks,
check them off with a strikethrough animation, and edit them in place. Changes
show up live in every open tab or device signed in to the same account.

Live at <https://tasklist.justinrmiller.net>.

## Features

- Add, rename (inline), complete and delete tasks
- Filter the list: All, Incomplete, Completed (`/`, `/incomplete`, `/completed`)
- Live updates across tabs and devices via Turbo Streams over Action Cable
- Installable as a PWA (manifest and service worker at `/manifest` and `/service-worker`)
- Per-user task lists; there is no public sign-up

## Stack

- Ruby 4.0 (see `.ruby-version`) and Rails 8.1
- SQLite for data, and for Action Cable via `solid_cable`
- Hotwire (Turbo + Stimulus) with import maps; no Node build step
- Propshaft and plain CSS in `app/assets/stylesheets/application.css`
- Rails 8 built-in authentication (`has_secure_password`)
- Deployed with Kamal behind Thruster

## Getting started

Prerequisites: Ruby matching `.ruby-version` and SQLite 3.

```sh
bin/setup        # install gems, prepare the database, start the server
```

Or, if you're already set up, start the server with `bin/dev`. The app runs at
<http://localhost:3000>.

### Creating a user

There's no sign-up page. Create users from the Rails console:

```sh
bin/rails console
```

```ruby
User.create!(email: "you@example.com", password: "secret123")
```

Signed-in users can change their email and password at `/account/edit`.

## Tests and checks

```sh
bin/rails test           # models, controllers, integration
bin/rails test:system    # browser tests (needs Chrome and a matching chromedriver)
bin/rubocop              # style
bin/brakeman             # security scan
bin/ci                   # all of the above, as CI runs them
```

## Deployment

Pushes to `main` run CI in GitHub Actions (`.github/workflows/ci.yml`); when
the tests pass, the same workflow deploys with `kamal deploy`. Configuration
is in `config/deploy.yml`.

Secrets are read from 1Password at deploy time (`.kamal/secrets`), so CI
needs the `OP_SERVICE_ACCOUNT_TOKEN` and `SSH_PRIVATE_KEY` repository secrets.

To deploy by hand, with the 1Password CLI signed in:

```sh
bundle exec kamal deploy
```

Useful aliases once deployed:

```sh
bundle exec kamal console   # Rails console on the server (e.g. to create users)
bundle exec kamal logs      # tail the app logs
bundle exec kamal shell     # bash inside the app container
```

The SQLite databases live in the `taskapp_storage` Docker volume, mounted at
`/rails/storage`.
