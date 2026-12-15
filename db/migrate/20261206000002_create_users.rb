class CreateUsers < ActiveRecord::Migration[7.1]
  def change
    create_table :users do |t|
      t.string :user_code, null: false, limit: 20     # the unique "User ID" used to log in (e.g. U101)
      t.string :name, null: false, limit: 100
      t.string :email, null: false, limit: 100
      t.string :phone, limit: 20
      t.string :role, null: false, limit: 50, default: "Student"
      t.string :password_digest, null: false

      t.timestamps
    end

    add_index :users, :user_code, unique: true
    add_index :users, :email, unique: true
  end
end
