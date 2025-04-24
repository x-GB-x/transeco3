class CreateRoutePoints < ActiveRecord::Migration[8.0]
  def change
    create_table :route_points do |t|
      t.decimal :latitude
      t.decimal :longitude
      t.time :stop_time
      t.references :route, null: false, foreign_key: true
      t.string :description

      t.timestamps
    end
  end
end
