class CartsController < ApplicationController
  include StoreIndexCounter
  before_action :reset_page_view_counter, only: %i[ update destroy ]
  allow_unauthenticated_access only: %i[ create update destroy ]
  before_action :set_cart, only: %i[ show edit update destroy ]
  rescue_from ActiveRecord::RecordNotFound, with: :invalid_cart
  # GET /carts or /carts.json
  def index
    @carts = Cart.all
  end

  # GET /carts/1 or /carts/1.json
  def show
  end

  # GET /carts/new
  def new
    @cart = Cart.new
  end

  # GET /carts/1/edit
  def edit
  end

  # POST /carts or /carts.json
  def create
    @cart = Cart.new(cart_params)

    respond_to do |format|
      if @cart.save
        format.html { redirect_to @cart, notice: "Cart was successfully created." }
        format.json { render :show, status: :created, location: @cart }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @cart.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /carts/1 or /carts/1.json
  def update
    respond_to do |format|
      if @cart.update(cart_params)
        format.html { redirect_to @cart, notice: "Cart was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @cart }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @cart.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /carts/1 or /carts/1.json
  def destroy
    @cart.destroy! if @cart.id == session[:cart_id]
    session[:cart_id] = nil

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to store_index_path, notice: "Your cart is currently empty", status: :see_other }
      format.json { head :no_content }
    end
  end

  # Use callbacks to share common setup or constraints between actions.
  private def set_cart
    @cart = Cart.find_by_id(params.expect(:id))
  end

  # Only allow a list of trusted parameters through.
  private def cart_params
    params.fetch(:cart, {})
  end

  private def invalid_cart
    logger.error "Attempt to access invalid cart #{params[:id]}"
    redirect_to store_index_url, notice: "Invalid cart"
  end
end
