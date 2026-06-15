class Chatroom < ApplicationRecord
    validates :name, length: { maximum: 100 }
    has_many :memberships, dependent: :destroy
    has_many :users, through: :memberships
    has_many :messages, dependent: :destroy
    enum :chatroom_type, { chat: "chat", groupchat: "groupchat" }
    enum :theme, { light_cyan: "lightcyan", midnight_blue: "midnightblue", light_gray: "lightgray", chartreuse: "chartreuse" }
end
