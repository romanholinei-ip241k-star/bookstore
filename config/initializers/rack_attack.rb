# Обмеження частоти запитів: захист від brute-force, credential stuffing
# та спаму реєстрацій/замовлень.
#
# Для кількох процесів або інстансів замініть MemoryStore на спільний
# Redis-сховище, інакше ліміти діятимуть окремо в кожному процесі.
class Rack::Attack
  Rack::Attack.cache.store = ActiveSupport::Cache::MemoryStore.new

  # Не більше 10 спроб входу з однієї IP за 3 хвилини.
  throttle("login/ip", limit: 10, period: 3.minutes) do |req|
    req.ip if req.post? && req.path == "/login"
  end

  # Не більше 5 спроб входу для одного email за 20 хвилин.
  throttle("login/email", limit: 5, period: 20.minutes) do |req|
    if req.post? && req.path == "/login"
      req.params["email"].to_s.strip.downcase.presence
    end
  end

  # Не більше 5 реєстрацій з однієї IP за годину.
  throttle("signup/ip", limit: 5, period: 1.hour) do |req|
    req.ip if req.post? && req.path == "/signup"
  end

  # Не більше 20 оформлень замовлення з однієї IP за годину.
  throttle("checkout/ip", limit: 20, period: 1.hour) do |req|
    req.ip if req.post? && req.path == "/orders"
  end

  self.throttled_responder = lambda do |_request|
    [429, { "Content-Type" => "text/plain; charset=utf-8" },
     ["Забагато спроб. Спробуйте пізніше."]]
  end
end

# У тестах вмикаємо точково, щоб ліміти не впливали на інші сценарії.
Rack::Attack.enabled = !Rails.env.test?
