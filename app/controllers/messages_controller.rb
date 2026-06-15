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
  end

  def update
    @message = Message.find(params[:id])
    if DateTime.now - @message.created_at > 1000*60*60*24
      flash[:alert] = "You can only modify this message within 1 day"
      redirect_to chatroom_path(params[:chatroom_id])
    end
    if params[:status] == "deleted"
      @message.content = "Message has been deleted"
      @message.deleted = true
      @message.save
    elsif params[:status] == "updated"
      @message.update(message_params)
    end
  end

  private
  def message_params
    params.require(:message).permit(:content)
  end
end
