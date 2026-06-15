class RemoveAdminIdFromChatroom < ActiveRecord::Migration[8.1]
  def change
    remove_column :chatrooms, :admin_id
  end
end
