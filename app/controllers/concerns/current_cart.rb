module CurrentCart
  extend ActiveSupport::Concern
  # we mark the method as private, which prevents Rails from ever making it available as an action on the controller.
  private def set_cart
    @cart = Cart.find_by_id(session[:cart_id])
    unless @cart
      @cart = Cart.create
      session[:cart_id] = @cart.id
    end
  end
end
