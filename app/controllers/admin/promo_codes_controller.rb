module Admin
  class PromoCodesController < BaseController
    before_action :set_promo_code, only: %i[edit update destroy]

    def index
      @promo_codes = PromoCode.order(created_at: :desc)
    end

    def new
      @promo_code = PromoCode.new
    end

    def create
      @promo_code = PromoCode.new(promo_code_params)

      if @promo_code.save
        redirect_to admin_promo_codes_path, notice: "Промокод #{@promo_code.code} створено."
      else
        render :new, status: 422
      end
    end

    def edit; end

    def update
      if @promo_code.update(promo_code_params)
        redirect_to admin_promo_codes_path, notice: "Промокод #{@promo_code.code} оновлено."
      else
        render :edit, status: 422
      end
    end

    def destroy
      code = @promo_code.code

      if @promo_code.destroy
        redirect_to admin_promo_codes_path, notice: "Промокод #{code} видалено."
      else
        redirect_to admin_promo_codes_path,
                    alert: "Промокод #{code} не можна видалити: його вже використано в замовленнях."
      end
    end

    private

    def set_promo_code
      @promo_code = PromoCode.find(params[:id])
    end

    def promo_code_params
      params.require(:promo_code).permit(
        :code, :discount_percent, :minimum_total, :usage_limit, :active, :expires_at
      )
    end
  end
end
