class UsersController < ApplicationController
  before_action :set_user, only: %i[ show edit update destroy ]
  before_action :initialize_address, only: %i[ edit update ]

  # GET /users or /users.json
  def index
    @users = User.order(:name).includes(:address)
  end

  # GET /users/1 or /users/1.json
  def show
  end

  # GET /users/orders
  def orders
    @orders = resume_session&.user&.orders&.includes(line_items: :product)
    render "users/orders", layout: "myorders"
  end

  # GET /users/line_items
  def line_items
    @line_items = resume_session&.user&.line_items
    render "users/line_items", layout: "myorders"
  end
  # GET /users/new
  def new
    @user = User.new
    @user.build_address
  end

  # GET /users/1/edit
  def edit
  end

  # POST /users or /users.json
  def create
    @user = User.new(user_params)
    respond_to do |format|
      if @user.save
        format.html { redirect_to users_url, notice: t(".successful_creation", name: @user.name) }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  # PATCH/PUT /users/1 or /users/1.json
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to users_url, notice: t(".successful_updation", name: @user.name), status: :see_other }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  # DELETE /users/1 or /users/1.json
  def destroy
    @user.destroy!

    respond_to do |format|
      format.html { redirect_to users_path, notice: t(".successful_deletion"), status: :see_other }
      format.json { head :no_content }
    end
  end

  rescue_from User::Error do
    redirect_to users_url, notice: t("users.destroy.last_user_cannot_be_deleted")
  end

  private def set_user
    @user = User.find(params.expect(:id))
  end

  # Only allow a list of trusted parameters through.
  private def user_params
    params.expect(user: [ :name, :email_address, :password, :password_confirmation, address_attributes: [ :city, :state, :country, :pincode ] ])
  end

  private def initialize_address
    @address = @user.build_address unless @user.address
  end
end
