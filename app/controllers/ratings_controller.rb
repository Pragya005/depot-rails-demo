class RatingsController < ApplicationController
  before_action :set_product

  def create
    @rating = @product.ratings.find_or_initialize_by(user: Current.user)
    @rating.score = rating_params[:score]
    respond_to do |format|
      if @rating.save
        format.turbo_stream
        format.html { redirect_to @product, notice: "Rating saved successfully." }
      else
        format.turbo_stream { render :create, status: :unprocessable_entity }
        format.html { redirect_to @product, alert: @rating.errors.full_messages }
      end
    end
  end

  private def set_product
    @product = Product.find(params[:product_id])
  end

  private def rating_params
    params.expect(rating: [ :score ])
  end
end
