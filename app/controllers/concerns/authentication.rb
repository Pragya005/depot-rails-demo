module Authentication
  extend ActiveSupport::Concern
  SESSION_TIMEOUT = 5.minutes
  included do
    before_action :require_authentication
    before_action :check_inactivity_time
    helper_method :authenticated?
  end

  class_methods do
    def allow_unauthenticated_access(**options)
      skip_before_action :require_authentication, **options
    end
  end

  private def check_inactivity_time
    resume_session
    return unless Current.session
    if Current.session.updated_at < SESSION_TIMEOUT.ago
      terminate_session
      flash[:alert] = "You have been logged out due to inactivity of 5 minutes"
      redirect_to new_session_url
    else
      Current.session.touch
    end
  end

  private def authenticated?
    resume_session
  end

  private def require_authentication
    resume_session || request_authentication
  end

  private def resume_session
    Current.session ||= find_session_by_cookie
  end

  private def find_session_by_cookie
    Session.find_by(id: cookies.signed[:session_id]) if cookies.signed[:session_id]
  end

  private def request_authentication
    session[:return_to_after_authenticating] = request.url
    flash[:notice] = "Please login to proceed"
    redirect_to new_session_path
  end

  private def after_authentication_url
    return admin_reports_url if Current.session&.user&.role == "admin"
    session.delete(:return_to_after_authenticating) || store_index_url
  end

  private def start_new_session_for(user)
    user.sessions.create!(user_agent: request.user_agent, ip_address: request.remote_ip).tap do |session|
      Current.session = session
      cookies.signed.permanent[:session_id] = { value: session.id, httponly: true, same_site: :lax }
    end
  end

  private def terminate_session
    Current.session.destroy
    cookies.delete(:session_id)
    cookies.delete(:page_hit_counter)
  end
end
