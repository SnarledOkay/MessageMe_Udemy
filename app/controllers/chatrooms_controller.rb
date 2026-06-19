class ChatroomsController < ApplicationController
    before_action :require_logged_in
    before_action :get_all_chatrooms
    before_action :set_chatroom, only: [ :show, :edit, :update, :destroy ]

    def index
    end

    def show
        if session[:last_chatroom_id].present?
            last_membership = Membership.find_by(user_id: current_user.id, chatroom_id: session[:last_chatroom_id])
            last_membership&.update(last_read_at: DateTime.current)
        end
        @messages = Message.where(chatroom_id: params[:id])
        @message = Message.new
        @memberships = @chatroom.memberships
        exist_memberships = @memberships.pluck(:user_id)
        @friends = current_user.friends.where.not(id: exist_memberships)

        session[:last_chatroom_id] = @chatroom.id
    end

    def new
        @chatroom = Chatroom.new
        sent_request = current_user.friendships.where(status: "accepted").pluck(:receiver_id)
        received_request = current_user.received_friendships.where(status: "accepted").pluck(:sender_id)
        @friends = User.where(id: sent_request + received_request)
    end

    def create
        if chatroom_params[:member_ids].size < 3
            # Only persists for the current request
            flash.now[:alert] = "Group chat must contain at least 3 members"
            render :new and return
        end
        chatroom_info = { name: chatroom_params[:name], theme: chatroom_params[:theme] }
        @chatroom = Chatroom.new(chatroom_info)
        if @chatroom.name == ""
            @chatroom.name = "Group chat created by #{current_user.username}"
        end
        if @chatroom.theme == ""
            @chatroom.theme = "light_cyan"
        end
        @chatroom.chatroom_type = "groupchat"
        if @chatroom.save
            flash[:notice] = "New chatroom created!"
            Message.create(chatroom_id: @chatroom.id, message_type: "system", content: "Group chat has been created! Say hi to each other!")
            Membership.create(chatroom_id: @chatroom.id, user_id: current_user.id, role: "admin")
            chatroom_params[:member_ids].each do |member|
                Membership.create(chatroom_id: @chatroom.id, user_id: member, role: "member")
            end
            redirect_to @chatroom
        else
            flash[:alert] = "Something went wrong!"
            redirect_to chatrooms_path
        end
    end

    def edit
    end

    def update
        chatroom_info = { name: chatroom_params[:name], theme: chatroom_params[:theme] }
        if @chatroom.update(chatroom_info)
            flash[:notice] = "Changes saved!"
            redirect_to @chatroom
        else
            flash.now[:alert] = "Something went wrong!"
            render :edit
        end
    end

    def destroy
        @chatroom.destroy
        flash[:notice] = "Chatroom has been deleted!"
        redirect_to chatrooms_path
    end

    private
    def get_all_chatrooms
        @chatrooms = current_user.chatrooms
    end
    def set_chatroom
        @chatroom = Chatroom.find(params[:id])
    end
    def chatroom_params
        params.require(:chatroom).permit(:name, :theme, member_ids: [])
    end
end
