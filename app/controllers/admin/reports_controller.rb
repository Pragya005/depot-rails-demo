module Admin
  class ReportsController < Admin::BaseController
    def index
      from_date = params[:from].present? ? Date.parse(params[:from]) : 5.days.ago
      to_date = params[:to].present? ? Date.parse(params[:to]) : Date.today
<<<<<<< HEAD
      @recent_orders = Order.by_date(from: from_date, to: to_date).order(created_at: :desc)
=======
      @recent_orders = Order.by_date(from_date, to_date).order(created_at: :desc)
>>>>>>> origin/mailers
    end
  end
end
