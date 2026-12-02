class Admin::ReportsController < ApplicationController
  include Authentication
  before_action :require_authentication
  before_action :require_admin_role
  def index
    from_date = params[:from].present? ? Date.parse(params[:from]) : 5.days.ago
    to_date = params[:to].present? ? Date.parse(params[:to]) : Date.today
    @recent_orders = Order.by_date(from: from_date, to: to_date).order(created_at: :desc)
  end

  private def require_admin_role
    redirect_to store_index_path, alert: "You don't have privileges to access this page." unless Current.session&.user&.role == "admin"
  end
end
