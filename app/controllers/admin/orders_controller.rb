module Admin
  class OrdersController < BaseController
    before_action :set_order, only: %i[show update destroy]

    def index
      @orders = Order.includes(:user, order_items: :book).recent
      @orders = @orders.where(status: params[:status]) if valid_status?(params[:status])
      @status_counts = Order.group(:status).count
    end

    def show; end

    def update
      status = params.dig(:order, :status)

      unless valid_status?(status)
        redirect_to admin_order_path(@order), alert: "Невідомий статус замовлення."
        return
      end

      if @order.cancelled? && status != "cancelled"
        redirect_to admin_order_path(@order),
                    alert: "Скасоване замовлення не можна відновити — створіть нове."
        return
      end

      if status == "cancelled"
        if @order.cancellable?
          @order.cancel!(actor: current_user, source: "admin")
          redirect_to admin_order_path(@order), notice: "Замовлення скасовано, книги повернено на склад."
        else
          redirect_to admin_order_path(@order), alert: "Це замовлення вже не можна скасувати."
        end
      else
        previous_status = @order.status
        if @order.update(status: status)
          @order.record_status_change!(from: previous_status, to: status, actor: current_user, source: "admin")
          redirect_to admin_order_path(@order), notice: "Статус замовлення оновлено."
        else
          redirect_to admin_order_path(@order), alert: "Не вдалося оновити статус."
        end
      end
    end

    def destroy
      unless @order.cancelled?
        redirect_to admin_order_path(@order),
                    alert: "Видалити можна лише скасоване замовлення."
        return
      end

      number = @order.number
      if @order.destroy
        redirect_to admin_orders_path, notice: "Замовлення #{number} видалено."
      else
        redirect_to admin_order_path(@order), alert: "Не вдалося видалити замовлення."
      end
    end

    private

    def set_order
      @order = Order.includes(order_items: :book).find_by!(public_token: params[:id])
    end

    def valid_status?(status)
      status.present? && Order.statuses.key?(status)
    end
  end
end
