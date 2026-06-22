class MembershipsController < ApplicationController
  before_action :require_admin, only: [ :update ]
  before_action :set_chatroom, only: [ :index, :create, :destroy ]
  def index
    @chatrooms = Chatroom.all
    @memberships = @current_chatroom.memberships
  end

  def new
  end

  def create
    member_ids = params[:member_ids]&.reject(&:blank?) || []
    if member_ids.empty?
      flash[:alert] = "Select at least 1 friend to invite."
      redirect_back fallback_location: root_path
      return
    end
    member_ids.each do |member_id|
      next if Membership.exists?(chatroom_id: @chatroom.id, user_id: member_id.to_i)
      Membership.create(chatroom_id: @chatroom.id, user_id: member_id.to_i, role: "member")
      new_member = User.find(member_id.to_i)
      Message.create(chatroom_id: @chatroom.id, message_type: "system", content: "#{new_member.username} has been invited to the chatroom.")
    end
    flash[:notice] = "Friends has been invited!"
    redirect_to chatroom_path(@chatroom)
  end

  def destroy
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
        redirect_to chatrooms_path
        return
      end
      if @current_membership.role == "admin"
        flash[:alert] = "You must assign another user as Admin before leaving."
        redirect_to @chatroom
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
    @current_membership = Membership.find_by(chatroom_id: params[:chatroom_id], user_id: current_user.id)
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
        @membership.role = "admin"
        @current_membership.role = "vice_admin"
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

  def set_chatroom
    @chatroom = Chatroom.find(params[:chatroom_id])
  end
end
