class LineItemsController < ApplicationController
  allow_unauthenticated_access only: %i[ create ]
  include CurrentCart
  include StoreIndexCounter
  before_action :set_cart, only: %i[ create ]
  before_action :reset_page_view_counter, only: %i[ create ]
  before_action :set_line_item, only: %i[ show edit update destroy ]

  # GET /line_items or /line_items.json
  def index
    @line_items = LineItem.all
  end

  # GET /line_items/1 or /line_items/1.json
  def show
  end

  # GET /line_items/new
  def new
    @line_item = LineItem.new
  end

  # GET /line_items/1/edit
  def edit
  end

  # POST /line_items or /line_items.json
  def create
    product = Product.find_by_id(params[:product_id])
    @line_item = @cart.add_product(product)

    respond_to do |format|
      if @line_item.save
        format.turbo_stream { @current_item = @line_item }
        format.html { redirect_to store_index_url }
        format.json { render :show, status: :created, location: @line_item }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @line_item.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /line_items/1 or /line_items/1.json
  def update
    @cart = @line_item.cart
    @line_item.change_quantity(params[:amount].to_i)
    updated = @line_item.destroyed? || @line_item.save

    respond_to do |format|
      if updated
        format.turbo_stream
        format.html { redirect_to store_index_url }
        format.json { render :show, status: :created, location: @line_item }
      else
        format.turbo_stream { render :update, status: :unprocessable_content }
        format.html { redirect_to store_index_url }
        format.json { render json: @line_item.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /line_items/1 or /line_items/1.json
  def destroy
    @line_item.destroy!
    respond_to do |format|
      format.html { redirect_to store_index_url, notice: "Line item was successfully destroyed.", status: :see_other }
      format.json { head :no_content }
    end
  end

  # Use callbacks to share common setup or constraints between actions.
  private def set_line_item
    @line_item = LineItem.find_by_id(params.expect(:id))
    render_object_not_found unless @line_item
  end

  # Only allow a list of trusted parameters through.
  private def line_item_params
    params.expect(line_item: [ :product_id ])
  end
end
