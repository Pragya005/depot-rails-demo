class CreateAddresses < ActiveRecord::Migration[8.1]
  def change
    create_table :addresses do |t|
      t.string :state
      t.string :city
      t.string :country
<<<<<<< HEAD
      t.integer :pincode
      t.references :user, null: false, foreign_key: true
=======
      t.string :pincode
      t.references :user, null: false, foreign_key: true, index: { unique: true }
>>>>>>> origin/mailers
      t.timestamps
    end
  end
end
