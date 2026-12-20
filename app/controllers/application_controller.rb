class ApplicationController < ActionController::Base
  before_action :set_i18n_locale_from_params
  include Authentication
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
        flash.now[:notice] =
          "#{params[:locale]} translation not available"
        logger.error flash.now[:notice]
      end
    else
      I18n.locale = I18n.default_locale
    end
  end

  private def render_object_not_found
    if request.format.json?
      render json: { error: "Object not found!!" }, status: :not_found
    elsif request.format.html?
      render "application/not_found", status: :not_found
    else
      render plain: "Object not found!!", status: :not_found
    end
  end
end
