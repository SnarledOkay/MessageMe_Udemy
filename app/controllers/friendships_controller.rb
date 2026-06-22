class FriendshipsController < ApplicationController
    before_action :require_logged_in
    def index
        @sent_requests = Friendship.where(sender_id: current_user.id, status: "pending")
        @received_requests = Friendship.where(receiver_id: current_user.id, status: "pending")
    end

    def update
        friendship = Friendship.find_by(receiver_id: current_user.id, sender_id: params[:sender_id])
        if friendship
            friendship.status = "accepted"
            friendship.save
            new_chatroom = Chatroom.create(chatroom_type: "chat", theme: "lightcyan")
            Membership.create(chatroom_id: new_chatroom.id, user_id: current_user.id, role: "member")
            Membership.create(chatroom_id: new_chatroom.id, user_id: friendship.sender_id, role: "member")
            Message.create(chatroom_id: new_chatroom.id, message_type: "system", content: "You can now start messaging each other")

            flash[:notice] = "Friend request accepted!"
            redirect_back fallback_location: root_path
        else
            flash[:alert] = "Something went wrong."
            redirect_back fallback_location: root_path
        end
    end

    def create
        # "#where" returns a collection, so always true instead of nil
        Friendship.find_by(receiver_id: params[:receiver_id], sender_id: current_user.id)&.destroy
        friendship = Friendship.new(sender_id: current_user.id, receiver_id: params[:receiver_id])
        if friendship.save
            flash[:notice] = "Friend request sent successfully!"
        else
            flash[:alert] = "Something went wrong."
        end
        redirect_back fallback_location: root_path
    end

    def destroy
        if params[:type] == "cancel"
            friendship = Friendship.find_by(id: params[:id])
            friendship&.destroy
            flash[:notice] = "Request cancelled!"
        elsif params[:type] == "reject"
            friendship = Friendship.find_by(id: params[:id])
            friendship&.destroy
            flash[:notice] = "Request rejected!"
        else
            # friendship = Friendship.where(sender_id: current_user.id, receiver_id: params[:friend_id]).or(Friendship.where(sender_id: params[:friend_id], receiver_id: current_user.id)).first
            friendship = Friendship.find(params[:id])
            friendship&.destroy
            flash[:notice] = "Unfriend user successfully!"
        end
        redirect_back fallback_location: root_path
    end
end
