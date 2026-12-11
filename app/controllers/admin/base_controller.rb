class Admin::BaseController < ApplicationController
  include Authentication
  before_action :require_admin_role

  private def require_admin_role
    redirect_to store_index_path, alert: "You don't have privileges to access this page." unless Current.session&.user&.role == "admin"
  end
end
