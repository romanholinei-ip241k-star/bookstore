require "test_helper"

class RateLimitingTest < ActionDispatch::IntegrationTest
  setup do
    Rack::Attack.enabled = true
    Rack::Attack.cache.store.clear
  end

  teardown do
    Rack::Attack.enabled = false
    Rack::Attack.cache.store.clear
  end

  test "valid login still works when throttling is enabled" do
    user = create_user(email: "rate-limit-ok@example.com")

    post login_path, params: { email: user.email, password: "password123" }

    assert_redirected_to root_path
  end

  test "repeated failed logins for one email are throttled" do
    5.times do
      post login_path, params: { email: "attacker@example.com", password: "wrong" }
      assert_response 422
    end

    post login_path, params: { email: "attacker@example.com", password: "wrong" }

    assert_response 429
    assert_match(/Забагато спроб/, response.body)
  end
end
