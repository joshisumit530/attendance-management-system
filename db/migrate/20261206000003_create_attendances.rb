class CreateAttendances < ActiveRecord::Migration[7.1]
  def change
    create_table :attendances do |t|
      t.references :user, null: false, foreign_key: true
      t.date :date, null: false
      t.string :status, null: false, limit: 20

      t.timestamps

      t.check_constraint "status IN ('Present', 'Absent')", name: "attendances_status_check"
    end

    # One record per user per day: duplicates are blocked by the database too, not only by the model.
    add_index :attendances, %i[user_id date], unique: true
    add_index :attendances, :date
  end
end
