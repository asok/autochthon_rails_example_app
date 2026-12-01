# Autochthon Rails example app

A Rails 8.1 app (SQLite) showing [Autochthon](https://github.com/asok/autochthon)
1.1: translations live in the database through Autochthon's ActiveRecord
backend and are edited either in its admin UI, mounted at `/autochthon`, or
in context, by clicking them right on the app's pages.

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

Open <http://localhost:3000>. The home page shows translated text: a heading,
the `home.greeting` translation, a link with a `title` attribute, a small
form (a placeholder, a `<select>` with options, a submit button) and the page
`<title>`.

### Edit in the admin UI

Follow the link to the admin UI at <http://localhost:3000/autochthon>. Search
for `home.greeting`, press **Edit** on its row, change the text and press
**Save**. Reload the home page to see the new text. "Reset to the YAML text"
on the home page deletes the database copy, so the text from
`config/locales/en.yml` shows again.

### Edit in context

In development, edit mode is on by default, so the home page is already ready
for in-context editing:

* **Click** a translated text, such as the greeting or the heading, to open a
  dialog with its key, locale and stored value. **Save** stores the new value
  and shows it on the page straight away; **Save & reload** stores it and
  reloads the page.
* **Right-click** something whose translation is not clickable text, such as
  the email field (its placeholder), the "How often" select (its options), the
  Subscribe button (its value) or the admin link (its `title` tooltip), and
  pick the key from the menu. The page `<title>` is listed in that menu too.
  Hold **Shift** to get the browser's own menu.
* The date at the bottom is not editable: it is formatted with the `date.*`
  keys, which edit mode never annotates (`Autochthon.unannotated_keys`).

Edit mode is per browser. The header of the admin UI says whether it is on
("Edit mode is on in this browser") and turns it off or on again (**Turn off**
/ **Turn on**). That toggle is how editors turn it on in production, where it
is off by default; in development it lets you see the page as normal. Set
`Autochthon.edit_mode_in_development = false` in
`config/initializers/autochthon.rb` to start with it off.

Edit mode marks each translation with invisible characters, so code that
compares strings against translations (`params[:x] == t("...")`) can behave
differently in edit mode. See Autochthon's README for this and the other
trade-offs.

Re-running `bin/setup` keeps your edits: the import only runs when the
database is created. `bin/setup --reset` recreates the database and imports
the YAML text again. Autochthon edits what the database holds, so a key added
to `config/locales/en.yml` later (for example after pulling this app's 1.1
changes into a database set up for 1.0) shows on the page but its dialog says
"no String translation" until you import it: `bin/rails autochthon:import`
(which also overwrites your edits with the YAML text).

## How Autochthon is set up

The Gemfile has:

```ruby
gem "autochthon", github: "asok/autochthon", branch: "issue-19-release-1-1-0"
gem "i18n-active_record", "~> 1.4"
```

The Gemfile points at the gem's 1.1.0 release branch until Autochthon 1.1 is
released, then at `gem "autochthon", "~> 1.1"`. To run against a local
checkout of the gem, check it out next to this app on that branch and run:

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

The engine also installs Autochthon's middleware, which renders pages in edit
mode for in-context editing.

### Who may edit

Autochthon asks `Autochthon.authorize` before serving the admin UI, its API
and in-context edit mode; the callable gets the Rack request, and a truthy
result grants access. This app has no users, so its
`config/initializers/autochthon.rb` trusts requests from this machine, in
every environment:

```ruby
Autochthon.authorize = ->(request) { ActionDispatch::Request.new(request.env).local? }
```

Browse the app at `localhost` and you are the editor. A request from another
machine gets `403 Forbidden` from the admin UI and never gets edit mode, even
with the edit-mode cookie. A real app checks its own users instead, e.g. with
Devise:

```ruby
Autochthon.authorize = ->(request) { request.env["warden"]&.user&.admin? }
```

Writes, including the edit-mode toggle, must also be same-origin
`application/json` requests, which the admin UI and the in-context editor
send; cross-site requests get `403`.

## Tests

```sh
bin/rails test          # the home page, resetting a translation, the edit-mode toggle
bin/rails test:system   # edits translations in the admin UI and in context, in headless Chrome
bin/ci                  # setup, importmap audit, both test suites and seeds
```

The system tests use [Cuprite](https://github.com/rubycdp/cuprite) and need
Google Chrome installed.
