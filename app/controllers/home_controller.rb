class HomeController < ApplicationController
  GREETING_KEY = "home.greeting".freeze

  def index
    @greeting_key = GREETING_KEY
    @greeting_in_database = Autochthon.backend.exists?(I18n.locale, GREETING_KEY)
  end
end
