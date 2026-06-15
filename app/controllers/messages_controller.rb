class MessagesController < ApplicationController
  def new
    @message = Message.new
  end

  def create
    @chatroom = Chatroom.find(params[:chatroom_id])
    # automatically set up 'chatroom_id' -> no risk of manipulating
    @message = @chatroom.messages.new(message_params)
    # manually set up -> less risk of manipulating info
    @message.user_id = current_user.id
    @message.message_type = "user"
    if @message.save
      redirect_to @chatroom
    else
      flash[:alert] = "Something went wrong!"
      redirect_to @chatroom
    end
  end

  def edit
    @message = Message.find(params[:id])
    if Time.current - @message.created_at > 24.hours
      flash[:alert] = "You can only modify message within 24 hours"
      redirect_back fallback_location: root_path
      return
    end
    @chatrooms = Chatroom.all
    @chatroom = Chatroom.find(params[:chatroom_id])

    @messages = @chatroom.messages
    render "chatrooms/show"
  end

  def update
    @message = Message.find(params[:id])
    @chatrooms = Chatroom.all
    @chatroom = @message.chatroom
    if params[:type] == "delete"
      @message.content = "Message has been deleted"
      @message.deleted = true
      @message.save
      redirect_to @message.chatroom
    else
      @message.content = message_params[:content]
      if @message.save
        flash[:notice] = "Message updated!"
      else
        flash[:alert] = @message.errors.full_messages.join(", ")
      end
      redirect_to @message.chatroom
    end
  end

  private
  def message_params
    params.require(:message).permit(:content)
  end
end
