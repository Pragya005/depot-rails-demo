class ApplicationController < ActionController::Base
  before_action :set_i18n_locale_from_params
  before_action :set_page_hit_counter, if: -> { request.get? }
  around_action :track_response_time
  include Authentication
  allow_unauthenticated_access only: :not_found
  skip_before_action :check_inactivity_time, only: :not_found
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  include ActiveStorage::SetCurrent
  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  def set_i18n_locale_from_params
    if params[:locale]
      if I18n.available_locales.map(&:to_s).include?(params[:locale])
        I18n.locale = params[:locale]
      else
        flash.now[:notice] = t("application.translation_not_available", locale: params[:locale])
        logger.error flash.now[:notice]
      end
    else
      I18n.locale = I18n.default_locale
    end
  end

  def default_url_options
    { locale: I18n.locale }
  end

  def not_found
    render plain: "Sorry, the requested page does not exist", status: :not_found
  end

  private def set_page_hit_counter
    cookies.signed[:page_hit_counter] ||= 0
    @hit_count = cookies.signed[:page_hit_counter].to_i + 1
    cookies.signed[:page_hit_counter] = { value: @hit_count }
  end

  private def track_response_time
    start_time = Time.now
    yield
    response_time = (Time.now - start_time) * 1000
    response.set_header("X-responded-in", "#{response_time}ms")
  end
end
