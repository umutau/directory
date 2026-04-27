class CreatePlaces < ActiveRecord::Migration[8.1]
  def change
    create_table :places do |t|
      t.string :name
      t.string :description
      t.references :category, null: false, foreign_key: true
      t.string :phone
      t.string :email
      t.string :website
      t.string :address
      t.string :city
      t.string :postal_code
      t.string :latitude
      t.string :longitude
      t.timestamps
    end
  end
end
