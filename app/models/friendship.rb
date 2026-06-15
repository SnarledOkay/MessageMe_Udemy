class Friendship < ApplicationRecord
    belongs_to :sender, class_name: "User"
    belongs_to :receiver, class_name: "User"
    enum :status, { pending: "pending", accepted: "accepted" }
    validate :no_duplicate_friendship

    private
    def no_duplicate_friendship
        existing = Friendship.where(sender_id: sender_id, receiver_id: receiver_id).or(Friendship.where(sender_id: receiver_id, receiver_id: sender_id)).where.not(id: id) # exclude self when updating
        if existing.exists?
            errors.add(:base, "Friendship already exists between these users")
        end
    end
end
