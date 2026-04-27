class Admin::SessionsController < ApplicationController
  layout "application"

  def new
  end

  def create
    if params[:password].present? && secure_compare(params[:password], admin_password)
      session[:admin_authenticated] = true
      redirect_to admin_root_path, notice: "Logged in as admin."
    else
      flash.now[:alert] = "Invalid password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    session.delete(:admin_authenticated)
    redirect_to admin_login_path, notice: "Logged out."
  end

  private

  def admin_password
    Rails.application.credentials.admin&.dig(:root_password).to_s
  end

  # Constant‑time comparison to avoid timing attacks
  def secure_compare(a, b)
    ActiveSupport::SecurityUtils.secure_compare(::Digest::SHA256.hexdigest(a), ::Digest::SHA256.hexdigest(b))
  end
end

