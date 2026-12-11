class Rating < ApplicationRecord
  belongs_to :user
  belongs_to :product
  validates :score, presence: true, numericality: { greater_than_or_equal_to: 0, less_than_or_equal_to: 5 }
  validates :user_id, uniqueness: { scope: :product_id }
  after_commit :broadcast_average_rating, on: %i[create update]

  private def broadcast_average_rating
    [ product, "products" ].each do |stream|
      broadcast_update_later_to stream,
        target: ActionView::RecordIdentifier.dom_id(product, :average_rating),
        partial: "products/average_rating",
        locals: { product: product }
    end
  end
end
