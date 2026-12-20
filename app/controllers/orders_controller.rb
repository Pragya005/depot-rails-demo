class OrdersController < ApplicationController
  allow_unauthenticated_access only: %i[ new create ]
  include CurrentCart
  before_action :set_order, only: %i[ show edit update destroy]
  before_action :set_cart, only: %i[ new create ]
  before_action :ensure_cart_isnt_empty, only: %i[ new ]

  # GET /orders or /orders.json
  def index
    @orders = Order.order(id: :asc)
  end

  # GET /orders/1 or /orders/1.json
  def show
  end

  # GET /orders/new
  def new
    @order = Order.new
  end

  # GET /orders/1/edit
  def edit
  end

  # PATCH/PUT /orders/:id or /orders/:id.json
  def update
    respond_to do |format|
      if @order.update(order_params)
        if @order.saved_change_to_ship_date?
          OrderMailer.ship_date_updated(@order).deliver_later
        end
        format.html { redirect_to @order, notice: "Order was successfully updated." }
        format.json { render :show, status: :ok, location: @order }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @order.errors, status: :unprocessable_content }
      end
    end
  end

  # POST /orders or /orders.json
  def create
    @order = Order.new(order_params)
    @order.add_line_items_from_cart(@cart)
    @order.user_id = resume_session&.user&.id
    respond_to do |format|
      if @order.save
        Cart.destroy(session[:cart_id])
        session[:cart_id] = nil
        ChargeOrderJob.perform_later(@order, pay_type_params.to_h)
        # @order.charge!(pay_type_params) - we dont do this because payment portal api can make our application slow
        format.html { redirect_to store_index_url(locale: I18n.locale), notice: I18n.t(".thanks") }
        format.json { render :show, status: :created, location: @order }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @order.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /orders/:id or /orders/:id.json
  def destroy
    @order.destroy!

    respond_to do |format|
      format.html { redirect_to orders_url, notice: "Order was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private def set_order
    @order = Order.find_by_id(params[:id])
    render_object_not_found unless @order
  end

  private def order_params
    params.expect(order: [ :name, :address, :email, :pay_type, :credit_no, :expiration_date, :routing_number, :account_number, :po, :ship_date ])
  end

  private def ensure_cart_isnt_empty
    if @cart.line_items.empty?
      redirect_to store_index_url, notice: "Your cart is empty"
    end
  end

  private def pay_type_params
    if order_params[:pay_type] == "Credit Card"
      params.require(:order).permit(:credit_card_number, :expiration_date)
    elsif order_params[:pay_type] == "Check"
      params.require(:order).permit(:routing_number, :account_number)
    elsif order_params[:pay_type] == "Purchase order"
      params.require(:order).permit(:po_number)
    else
      {}
    end
  end
end
