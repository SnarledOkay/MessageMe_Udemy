class Chatroom < ApplicationRecord
    validates :name, length: { maximum: 100 }
    has_many :memberships, dependent: :destroy
    has_many :users, through: :memberships
    has_many :messages, dependent: :destroy
    enum :chatroom_type, { chat: "chat", groupchat: "groupchat" }
    enum :theme, { light_cyan: "lightcyan", midnight_blue: "midnightblue", light_gray: "lightgray", chartreuse: "chartreuse", light_coral: "lightcoral", light_sea_green: "lightseagreen", violet: "violet" }

    def self.chat_between(user1_id, user2_id)
        user1_memberships = Membership.where(user_id: user1_id).pluck(:chatroom_id)
        user2_memberships = Membership.where(user_id: user2_id).pluck(:chatroom_id)
        common_chat_id = user1_memberships & user2_memberships
        where(id: common_chat_id, chatroom_type: "chat").first
    end
end
