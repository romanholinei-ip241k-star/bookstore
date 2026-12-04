require "test_helper"

class PromoCodeTest < ActiveSupport::TestCase
  test "normalizes code to uppercase without spaces" do
    promo = PromoCode.create!(code: " book10 ", discount_percent: 10)

    assert_equal "BOOK10", promo.code
  end

  test "rejects an invalid code format" do
    promo = PromoCode.new(code: "знижка", discount_percent: 10)

    assert_not promo.valid?
    assert promo.errors[:code].any?
  end

  test "calculates the discount amount" do
    promo = PromoCode.create!(code: "SAVE10", discount_percent: 10)

    assert_equal 20.to_d, promo.discount_for(200)
  end

  test "is not applicable below the minimum total" do
    promo = PromoCode.create!(code: "BIG", discount_percent: 10, minimum_total: 500)

    assert_not promo.applicable_to?(200)
    assert_equal 0.to_d, promo.discount_for(200)
  end

  test "is not applicable when expired or disabled" do
    expired = PromoCode.create!(code: "OLD", discount_percent: 10, expires_at: 1.day.ago)
    disabled = PromoCode.create!(code: "OFF", discount_percent: 10, active: false)

    assert_not expired.available?
    assert_not disabled.available?
  end

  test "is not applicable when the usage limit is reached" do
    promo = PromoCode.create!(code: "ONE", discount_percent: 10, usage_limit: 1, used_count: 1)

    assert_not promo.available?
  end
end
