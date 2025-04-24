class CreateVehicles < ActiveRecord::Migration[8.0]
  def change
    create_table :vehicles do |t|
      t.string :plate
      t.string :model
      t.integer :capacity
      t.references :driver, null: false, foreign_key: true

      t.timestamps
    end
  end
end
