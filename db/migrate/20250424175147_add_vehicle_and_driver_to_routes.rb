class AddVehicleAndDriverToRoutes < ActiveRecord::Migration[8.0]
  def change
    add_reference :routes, :vehicle, null: false, foreign_key: true
    # A linha abaixo foi removida porque a coluna driver_id já existe
    # add_reference :routes, :driver, null: false, foreign_key: true
  end
end

