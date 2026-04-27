class Admin::BaseController < ApplicationController
  layout "application"

  before_action :require_admin!

  private

  def require_admin!
    return if admin_authenticated?

    redirect_to admin_login_path, alert: "Please enter the admin password to continue."
  end

  def admin_authenticated?
    session[:admin_authenticated] == true
  end

  def admin_password
    Rails.application.credentials.admin&.dig(:root_password)
  end
end

