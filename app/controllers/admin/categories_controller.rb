module Admin
  class CategoriesController < Admin::BaseController
    def index
      @categories = Category.includes(sub_categories: :products)
    end
  end
end
