class PromoController < ApplicationController
  def apply
    code = params[:promo_code].to_s.strip.upcase
    promo = PromoCode.find_by(code: code)

    unless promo&.applicable_to?(current_cart.total)
      redirect_to new_order_path, alert: "Промокод недійсний або не підходить до цього замовлення."
      return
    end

    session[:promo_code] = promo.code
    redirect_to new_order_path,
                notice: "Промокод #{promo.code} застосовано: −#{promo.discount_percent}%."
  end

  def destroy
    session.delete(:promo_code)
    redirect_to new_order_path, notice: "Промокод прибрано."
  end
end
