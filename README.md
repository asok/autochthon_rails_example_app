# Autochthon Rails example app

A Rails 8.1 app (SQLite) showing [Autochthon](https://github.com/asok/autochthon):
translations live in the database through Autochthon's ActiveRecord backend and
are edited in its admin UI, mounted at `/autochthon`.

## Run it

You need Ruby 4.1 (`.ruby-version` says `4.1.0`; with chruby, `chruby 4.1.0`).
Until Ruby 4.1.0 is released, chruby matches `4.1.0-preview1`; rbenv, asdf and
mise need an exact version, so edit `.ruby-version` locally or use any Ruby
3.3+ (the oldest Ruby Autochthon supports).

```sh
git clone https://github.com/asok/autochthon_rails_example_app
cd autochthon_rails_example_app
bin/setup
```

`bin/setup` installs the gems, creates the database, copies the YAML
translations into it (`db/seeds.rb` runs `bin/rails autochthon:import`), and
starts the server. Use `bin/setup --skip-server` and then `bin/rails server` to
do it in two steps.

Open <http://localhost:3000>. The home page shows the `home.greeting`
translation and links to the admin UI at <http://localhost:3000/autochthon>.
There, type `home.greeting` in the Key filter, click its value, change it and
press OK. Reload the home page to see the new text. "Reset to the YAML text"
on the home page deletes the database copy, so the text from
`config/locales/en.yml` shows again.

Re-running `bin/setup` keeps your edits: the import only runs when the
database is created. `bin/setup --reset` recreates the database and imports
the YAML text again.

## How Autochthon is set up

The Gemfile has:

```ruby
gem "autochthon", github: "asok/autochthon", branch: "rails-8-upgrade"
gem "i18n-active_record", "~> 1.4"
```

The Gemfile points at the gem's `rails-8-upgrade` branch until Autochthon 1.0
is released. To run against a local checkout of the gem, check it out
next to this app on `rails-8-upgrade` and run:

```sh
bundle config set --local local.autochthon ../autochthon
```

The rest comes from `bin/rails generate autochthon:install`, run unmodified:

* `db/migrate/*_create_translations.rb`, the `translations` table,
* `config/initializers/autochthon.rb`, which sets `Autochthon.backend` to the
  ActiveRecord backend and chains it before the YAML files
  (`I18n::Backend::Chain`), so keys not yet in the database still translate,
* `mount Autochthon::Web => Autochthon.mount_point, as: "autochthon"` in
  `config/routes.rb`.

### Access outside development

Autochthon answers every request in development and test. In any other
environment it returns `403 Forbidden` until you tell it who may use it, in
`config/initializers/autochthon.rb`. The callable gets the Rack request; a
truthy result grants access. With Devise, for example:

```ruby
Autochthon.authorize = ->(request) { request.env["warden"]&.user&.admin? }
```

Writes must also be same-origin `application/json` requests, which the admin UI
sends; cross-site requests get `403`.

## Tests

```sh
bin/rails test          # the home page and resetting a translation
bin/rails test:system   # edits a translation in the real admin UI, in headless Chrome
bin/ci                  # setup, importmap audit, both test suites and seeds
```

The system test uses [Cuprite](https://github.com/rubycdp/cuprite) and needs
Google Chrome installed.
