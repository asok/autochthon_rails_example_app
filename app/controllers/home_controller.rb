class HomeController < ApplicationController
  def index
    @greeting_key = "home.greeting"
    @greeting_in_database = Autochthon.backend.exists?(I18n.locale, @greeting_key)
  end
end
