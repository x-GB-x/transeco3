class CreateAttendances < ActiveRecord::Migration[8.0]
  def change
    create_table :attendances do |t|
      t.references :user, null: false, foreign_key: true
      t.references :route, null: false, foreign_key: true
      t.date :date
      t.time :time
      t.decimal :latitude
      t.decimal :longitude

      t.timestamps
    end
  end
end
