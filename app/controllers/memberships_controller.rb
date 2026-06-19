class MembershipsController < ApplicationController
  before_action :require_admin, only: [ :update ]
  def index
    @chatroom = Chatroom.find(params[:chatroom_id])
    @chatrooms = Chatroom.all
    @memberships = @chatroom.memberships
  end

  def new
  end

  def create
  end

  def destroy
    @chatroom = Chatroom.find(params[:chatroom_id])
    @current_membership = Membership.find_by(chatroom_id: params[:chatroom_id], user_id: current_user.id)
    if params[:type] == "kick"
      @membership = Membership.find(params[:id])
      @member = User.find(@membership.user_id)
      if @membership.role == "member"
        if @current_membership.role == "member"
          flash[:alert] = "Only Admin or Vice Admin can perform this action."
          redirect_back fallback_location: root_path
          return
        end
      elsif @membership.role == "vice_admin"
        if @current_membership.role != "admin"
          flash[:alert] = "Only Admin can perform this action."
          redirect_back fallback_location: root_path
          return
        end
      end
      @membership.destroy
      flash[:notice] = "#{@member.username} has been removed from group."
      Message.create(chatroom_id: params[:chatroom_id], message_type: "system", content: "#{@member.username} has been removed from group.")
      redirect_back fallback_location: root_path
    elsif params[:type] == "leave"
      @current_membership = Membership.find_by(chatroom_id: params[:chatroom_id], user_id: current_user.id)
      if !@current_membership
        flash[:alert] = "Corresponding membership cannot be found."
        redirect_back fallback_location: root_path
        return
      end
      if @chatroom.memberships.count == 1
        @chatroom.destroy
        flash[:notice] = "Chatroom has been destroyed."
        @current_membership.destroy
        redirect_back fallback_location: root_path
        return
      end
      if @current_membership.role == "admin"
        flash[:alert] = "You must assign another user as Admin before leaving."
        redirect_back fallback_location :root_path
        return
      end
      @current_membership.destroy
      flash[:notice] = "You have left chatroom #{@chatroom.name}"
      Message.create(chatroom_id: params[:chatroom_id], message_type: "system", content: "#{current_user.username} has left the group.")
      redirect_to chatrooms_path
    end
  end

  def update
    @membership = Membership.find(params[:id])
    @member = User.find(@membership.user_id)
    if params[:type] == "demote"
      @membership.role = "member"
      if @membership.save
        flash[:notice] = "Member has been demoted."
        Message.create(chatroom_id: params[:chatroom_id], message_type: "system", content: "#{@member.username} has been demoted to Member.")
      else
        flash[:alert] = "Something went wrong."
      end
    else
      if params[:type] == "vice"
        @membership.role = "vice_admin"
        if @membership.save
          flash[:notice] = "Member has been promoted to Vice Admin"
          Message.create(chatroom_id: params[:chatroom_id], message_type: "system", content: "#{@member.username} has been promoted to Vice Admin")
        else
          flash[:alert] = "Something went wrong."
        end
      elsif params[:type] == "admin"
        @membership.role = "Admin"
        @current_membership.role = "Vice Admin"
        if @membership.save && @current_membership.save
          flash[:notice] = "You have assigned another member as Admin."
          Message.create(chatroom_id: params[:chatroom_id], message_type: "system", content: "#{@member.username} has been assigned as Admin")
          Message.create(chatroom_id: params[:chatroom_id], message_type: "system", content: "#{current_user.username} has been demoted to Vice Admin")
        else
          flash[:alert] = "Something went wrong."
        end
      end
    end
    redirect_back fallback_location: root_path
  end

  private
  def require_admin
    @membership = Membership.find_by(chatroom_id: params[:chatroom_id], user_id: current_user.id)
    if @membership.role != "admin"
      flash[:alert] = "Only Admin can perform this action."
      redirect_back fallback_location: root_path
    end
  end
end
