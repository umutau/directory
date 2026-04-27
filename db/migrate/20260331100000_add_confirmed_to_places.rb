class AddConfirmedToPlaces < ActiveRecord::Migration[8.1]
  def change
    add_column :places, :confirmed, :boolean, default: false, null: false
  end
end

