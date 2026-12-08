class CreateRatings < ActiveRecord::Migration[8.1]
  def change
    create_table :ratings do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.decimal :score

      t.timestamps
      t.index [ :user_id, :product_id ], unique: true
    end
  end
end
