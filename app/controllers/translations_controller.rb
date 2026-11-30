class TranslationsController < ApplicationController
  # Deletes the database copy of a translation, so the YAML text shows again.
  def destroy
    I18n::Backend::ActiveRecord::Translation.locale(I18n.locale).lookup(params.expect(:key)).delete_all
    redirect_to root_path
  end
end
