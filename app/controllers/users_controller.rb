class UsersController < ApplicationController
  def new
    @user = User.new
  end

  def create
    # role навмисно НЕ дозволяємо з форми — інакше будь-хто зробить себе адміном
    @user = User.new(user_params)
    if @user.save
      log_in(@user)
      redirect_to root_path, notice: "Реєстрацію завершено. Вітаємо, #{@user.name}!"
    else
      render :new, status: 422
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
