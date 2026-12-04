class SessionsController < ApplicationController
  def new; end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      back = session.delete(:return_to)
      back = root_path unless back.to_s.start_with?("/")
      log_in(user)
      redirect_to back, notice: "Вітаємо, #{user.name}!"
    else
      flash.now[:alert] = "Невірний email або пароль."
      render :new, status: 422
    end
  end

  def destroy
    log_out
    redirect_to root_path, notice: "Ви вийшли з акаунта."
  end
end
