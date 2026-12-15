class CreateAdmins < ActiveRecord::Migration[7.1]
  def change
    create_table :admins do |t|
      t.string :name, null: false, limit: 100
      t.string :email, null: false, limit: 100
      t.string :password_digest, null: false

      t.timestamps
    end

    add_index :admins, :email, unique: true
  end
end
