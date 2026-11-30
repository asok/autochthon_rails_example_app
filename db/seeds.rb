# Copies the YAML translations (config/locales/*.yml plus those of Rails and
# the gems) into the database, so the Autochthon admin UI can list and edit
# them. `bin/setup` runs this once, when it creates the database.
#
# Re-running it (`bin/rails db:seed`) overwrites edited translations with their
# YAML text again.
require "rake"
Rails.application.load_tasks unless Rake::Task.task_defined?("autochthon:import")
Rake::Task["autochthon:import"].invoke
