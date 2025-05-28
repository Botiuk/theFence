# frozen_string_literal: true

class MainController < ApplicationController
  skip_before_action :authenticate_user!, only: :index
  authorize_resource class: false

  def index; end
end
