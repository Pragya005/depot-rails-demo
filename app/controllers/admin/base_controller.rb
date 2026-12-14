class Admin::BaseController < ApplicationController
  include Authentication
  before_action :require_admin_role

  private def require_admin_role
<<<<<<< HEAD
    redirect_to store_index_path, alert: t("admin.base.access_denied") unless Current.session&.user&.role == "admin"
=======
    redirect_to store_index_path, alert: t("admin.access_denied") unless Current.session&.user&.role == "admin"
>>>>>>> origin/mailers
  end
end
