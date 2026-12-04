class OrdersController < ApplicationController
  before_action :require_items, only: %i[new create]
  before_action :require_login, only: :index

  def index
    @orders = current_user.orders.includes(order_items: :book).recent
  end

  def new
    @order = Order.new(
      customer_name: current_user&.name,
      email: current_user&.email
    )
    prepare_promo
  end

  def create
    @order = OrderPlacement.call(
      cart: current_cart,
      attributes: order_params,
      user: current_user,
      promo_code: current_promo_code
    )
    current_cart.clear
    session.delete(:promo_code)
    redirect_to @order, notice: "Дякуємо! Замовлення #{@order.number} оформлено."
  rescue OrderPlacement::EmptyCart
    redirect_to cart_path, alert: "Кошик порожній."
  rescue OrderPlacement::OutOfStock => e
    redirect_to cart_path, alert: e.message
  rescue OrderPlacement::InvalidPromoCode => e
    session.delete(:promo_code)
    redirect_to new_order_path, alert: e.message
  rescue ActiveRecord::RecordInvalid => e
    if e.record.is_a?(Order)
      @order = e.record
      prepare_promo
      render :new, status: 422
    else
      redirect_to cart_path, alert: "Не вдалося оформити замовлення. Спробуйте ще раз."
    end
  end

  def show
    @order = find_order
    response.set_header("Cache-Control", "no-store")
    response.set_header("X-Robots-Tag", "noindex, nofollow")

    authorize_order_access
  end

  def cancel
    @order = find_order
    return unless authorize_order_access(return_to: order_path(@order))

    unless @order.cancellable?
      redirect_to order_path(@order), alert: "Це замовлення вже не можна скасувати."
      return
    end

    @order.cancel!(actor: current_user, source: "customer")
    redirect_to order_path(@order), notice: "Замовлення скасовано, книги повернено на склад."
  end

  private

  def find_order
    Order.includes(order_items: :book).find_by!(public_token: params[:id])
  end

  # Гостьове замовлення доступне за токеном, замовлення акаунта — лише власнику.
  def authorize_order_access(return_to: request.fullpath)
    return true if @order.user_id.nil? || owner?(@order)

    if current_user
      # Не розкриваємо існування чужого замовлення.
      raise ActiveRecord::RecordNotFound
    else
      session[:return_to] = return_to
      redirect_to login_path, alert: "Увійдіть, щоб переглянути це замовлення."
      false
    end
  end

  def order_params
    params.require(:order).permit(:customer_name, :email, :phone, :address)
  end

  def owner?(order)
    current_user.present? && order.user_id == current_user.id
  end

  def prepare_promo
    @promo_code = current_promo_code
    if @promo_code && !@promo_code.applicable_to?(current_cart.total)
      session.delete(:promo_code)
      @promo_code = nil
    end
    @discount = @promo_code ? @promo_code.discount_for(current_cart.total) : 0.to_d
  end

  def require_items
    redirect_to cart_path, alert: "Кошик порожній." if current_cart.empty?
  end

  def require_login
    return if logged_in?

    session[:return_to] = orders_path
    redirect_to login_path, alert: "Увійдіть, щоб переглянути свої замовлення."
  end
end
