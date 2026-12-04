class ApplicationController < ActionController::Base
  helper_method :current_cart, :current_user, :logged_in?, :admin?

  private

  def current_cart
    @current_cart ||= Cart.new(session)
  end

  def current_user
    return @current_user if defined?(@current_user)

    @current_user = User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    current_user.present?
  end

  def admin?
    current_user&.admin? || false
  end

  # Вхід: чистимо сесію (захист від fixation), але зберігаємо кошик
  def log_in(user)
    cart = session[:cart]
    promo_code = session[:promo_code]
    reset_session
    session[:cart] = cart if cart
    session[:promo_code] = promo_code if promo_code
    session[:user_id] = user.id
  end

  def log_out
    cart = session[:cart]
    promo_code = session[:promo_code]
    reset_session
    session[:cart] = cart if cart
    session[:promo_code] = promo_code if promo_code
  end

  def current_promo_code
    return @current_promo_code if defined?(@current_promo_code)

    @current_promo_code = PromoCode.find_by(code: session[:promo_code]) if session[:promo_code].present?
  end

  def require_admin
    if !logged_in?
      session[:return_to] = request.fullpath if request.get?
      redirect_to login_path, alert: "Увійдіть як адміністратор, щоб виконати цю дію."
    elsif !admin?
      redirect_to root_path, alert: "Недостатньо прав: ця дія доступна лише адміністратору."
    end
  end

  def require_login
    return if logged_in?

    session[:return_to] = request.fullpath if request.get?
    redirect_to login_path, alert: "Увійдіть, щоб продовжити."
  end
end
