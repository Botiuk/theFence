# frozen_string_literal: true

class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :authenticate_user!

  include Pagy::Backend

  rescue_from CanCan::AccessDenied do |_exception|
    redirect_to root_url, alert: t('alert.cancan_access_denied')
  end

  rescue_from ActiveRecord::RecordNotFound do
    redirect_to root_path
  end

  def redirect_to_pagy_last_page(content)
    if (content.count.to_f / 10).ceil.positive?
      pagy(content, page: params[:page] || (content.count.to_f / 10).ceil, limit: 10)
    else
      pagy(content, limit: 10)
    end
  end

  def dates_of_archived_messages(start_date, end_date)
    return unless start_date.present? && end_date.present?

    return unless start_date > end_date

    params[:start_date] = end_date
    params[:end_date] = start_date
  end
end
