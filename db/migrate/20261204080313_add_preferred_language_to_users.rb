class AddPreferredLanguageToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :preferred_language, :string, default: "hindi"
  end
end
