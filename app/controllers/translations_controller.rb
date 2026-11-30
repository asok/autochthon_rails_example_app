class TranslationsController < ApplicationController
  # Writes go through the same authorize hook as the Autochthon admin UI.
  before_action { head :forbidden unless Autochthon.authorized?(request) }

  # Deletes the database copy of a translation, so the YAML text shows again.
  def destroy
    I18n::Backend::ActiveRecord::Translation.locale(I18n.locale).lookup(params.expect(:key)).delete_all
    redirect_to root_path
  end
end
