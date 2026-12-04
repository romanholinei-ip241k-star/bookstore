# Початкові дані для демонстрації книжкового магазину.
# Запуск: bin/rails db:seed  (повторний запуск безпечний — дані оновлюються)
#
# Кожна книга отримує готову SVG-обкладинку з app/assets/images/covers
# (генеруються скриптом script/generate_covers.rb).

categories = {
  "Класика" => "Перевірені часом твори світової та української літератури.",
  "Фентезі" => "Чарівні світи, епічні подорожі та давні пророцтва.",
  "Фантастика" => "Космос, майбутнє й технології, що змінюють людство.",
  "Детектив" => "Заплутані злочини та блискучі розслідування.",
  "Наука" => "Науково-популярні книги про світ навколо нас.",
  "Програмування" => "Практика розробки, архітектура та чистий код.",
  "Історія" => "Як формувалися суспільства, культури та цивілізації.",
  "Психологія" => "Про звички, мислення та щоденні рішення.",
  "Дитячі" => "Книги для наймолодших читачів і спільного читання.",
  "Поезія" => "Українська поетична класика."
}.map do |name, description|
  Category.find_or_initialize_by(name: name).tap do |category|
    category.description = description if category.respond_to?(:description=)
    category.save!
  end
end.index_by(&:name)

authors = {
  orwell: "Джордж Орвелл",
  tolkien: "Дж. Р. Р. Толкін",
  lewis: "К. С. Льюїс",
  herbert: "Френк Герберт",
  asimov: "Айзек Азімов",
  christie: "Агата Крісті",
  doyle: "Артур Конан Дойл",
  sagan: "Карл Саган",
  hawking: "Стівен Гокінг",
  martin: "Роберт Мартін",
  thomas: "Дейв Томас",
  matsumoto: "Юкіхіро Мацумото",
  franko: "Іван Франко",
  kobylianska: "Ольга Кобилянська",
  bulbakov: "Михайло Булгаков",
  exupery: "Антуан де Сент-Екзюпері",
  rowling: "Дж. К. Роулінг",
  harari: "Ювал Ной Харарі",
  clear: "Джеймс Клір",
  shevchenko: "Тарас Шевченко",
  spivak: "Олександр Співак"
}.transform_values { |name| Author.find_or_create_by!(name: name) }

# Прибираємо дублікати з пробілами в назві, що лишилися від ранніх версій сіду.
Book.where("title <> TRIM(title)").find_each do |book|
  book.destroy unless book.order_items.exists?
end

# title, author, category, price, old_price, pages, year, stock, color,
# cover_key, isbn, publisher, cover_type, featured, description
books = [
  ["1984", :orwell, "Класика", 289, 349, 328, 1949, 14, "#7a1f1f",
   "1984", "978-617-12-0001-1", "Видавництво Старого Лева", :paperback, true,
   "Антиутопія про тоталітарне суспільство, де Партія контролює все — навіть думки людей."],

  ["Колгосп тварин", :orwell, "Класика", 189, nil, 144, 1945, 20, "#3d6b3a",
   "kolhosp-tvaryn", "978-617-12-0002-8", "Видавництво Старого Лева", :paperback, false,
   "Алегорична казка про революцію тварин, що переросла в нову тиранію."],

  ["Володар Перснів: Хранителі", :tolkien, "Фентезі", 449, 529, 480, 1954, 9, "#2f4a3a",
   "volodar-persteniv", "978-617-12-0003-5", "Астон", :hardcover, true,
   "Початок епічної подорожі Фродо Торбина, що несе Перстень Всевладдя до Мордору."],

  ["Гобіт, або Туди і звідти", :tolkien, "Фентезі", 359, nil, 330, 1937, 12, "#8b5a2b",
   "hobit", "978-617-12-0004-2", "Астон", :hardcover, false,
   "Пригоди Більбо Торбина, який вирушає з гномами по скарб дракона Смоґа."],

  ["Хроніки Нарнії: Лев, відьма і шафа", :lewis, "Фентезі", 299, 349, 208, 1950, 7, "#4a6fa5",
   "narnia", "978-617-12-0005-9", "КСД", :hardcover, false,
   "Четверо дітей відкривають чарівну країну крізь шафу й стають учасниками давнього пророцтва."],

  ["Дюна", :herbert, "Фантастика", 499, 599, 704, 1965, 11, "#c0833a",
   "duna", "978-617-12-0006-6", "КСД", :hardcover, true,
   "Боротьба за пустельну планету Арракіс — єдине джерело дорогоцінної прянощі."],

  ["Я, робот", :asimov, "Фантастика", 259, nil, 288, 1950, 15, "#4b5a6a",
   "ya-robot", "978-617-12-0007-3", "Наш Формат", :paperback, false,
   "Збірка оповідань про три закони робототехніки та їхні парадокси."],

  ["Фундація", :asimov, "Фантастика", 319, nil, 320, 1951, 0, "#2d3e5e",
   "fundatsiia", "978-617-12-0008-0", "Наш Формат", :paperback, false,
   "Математик Гарі Селдон намагається скоротити темну епоху після падіння Галактичної імперії."],

  ["Вбивство у «Східному експресі»", :christie, "Детектив", 269, 319, 256, 1934, 18, "#6b2b4a",
   "skhidnyi-ekspres", "978-617-12-0009-7", "Фоліо", :paperback, false,
   "Еркюль Пуаро розслідує вбивство в потязі, заметеному снігом."],

  ["І не лишилось жодного", :christie, "Детектив", 279, nil, 272, 1939, 10, "#33333d",
   "i-ne-lyshylos-zhodnoho", "978-617-12-0010-3", "Фоліо", :paperback, false,
   "Десятеро незнайомців на острові гинуть один за одним згідно з дитячою лічилкою."],

  ["Пригоди Шерлока Холмса", :doyle, "Детектив", 329, 389, 400, 1892, 13, "#5a4a2b",
   "sherlock-holmes", "978-617-12-0011-0", "Фоліо", :hardcover, false,
   "Найвідоміші розслідування великого детектива з Бейкер-стріт."],

  ["Космос", :sagan, "Наука", 399, nil, 432, 1980, 8, "#1f3a5a",
   "kosmos", "978-617-12-0012-7", "Наш Формат", :hardcover, false,
   "Подорож Всесвітом від давніх уявлень до сучасної астрофізики."],

  ["Коротка історія часу", :hawking, "Наука", 339, 399, 256, 1988, 16, "#2b2b5a",
   "korotka-istoriia-chasu", "978-617-12-0013-4", "КСД", :hardcover, false,
   "Від Великого вибуху до чорних дір — про природу простору і часу."],

  ["Чистий код", :martin, "Програмування", 699, 799, 464, 2008, 21, "#2f6b6b",
   "chystyi-kod", "978-617-12-0014-1", "ArtHuss", :paperback, true,
   "Як писати читабельний, підтримуваний код і уникати поганих практик."],

  ["Програміст-прагматик", :thomas, "Програмування", 649, nil, 352, 1999, 17, "#6b4a2f",
   "prohramist-prahmatyk", "978-617-12-0015-8", "ArtHuss", :paperback, false,
   "Практичні поради та підходи для професійної розробки програмного забезпечення."],

  ["Мова програмування Ruby", :matsumoto, "Програмування", 599, nil, 448, 2008, 6, "#a52a2a",
   "ruby", "978-617-12-0016-5", "Діалектика", :paperback, false,
   "Довідник по Ruby від його творця — синтаксис, ООП, метапрограмування."],

  ["Захар Беркут", :franko, "Класика", 199, 249, 192, 1883, 22, "#5a6b2f",
   "zakhar-berkut", "978-617-12-0017-2", "Фоліо", :paperback, false,
   "Історична повість про боротьбу карпатської громади з монгольською навалою."],

  ["Земля", :kobylianska, "Класика", 219, nil, 176, 1902, 9, "#6b3a2f",
   "zemlia", "978-617-12-0018-9", "Видавництво Старого Лева", :paperback, false,
   "Психологічна новела про трагедію братів, розділених землею."],

  ["Практичний Ruby on Rails: Створення веб-додатків", :spivak, "Програмування", 720, 850, 512, 2023, 5, "#2f4a6b",
   "rails-book", "978-617-12-0019-6", "Діалектика", :paperback, false,
   "Покрокове створення веб-застосунку на Ruby on Rails: маршрути, контролери, моделі, база даних і тести."],

  ["Майстер і Маргарита", :bulbakov, "Класика", 379, 449, 480, 1967, 12, "#4a2f5a",
   "maiser-i-marharyta", "978-617-12-0020-2", "Видавництво Старого Лева", :hardcover, false,
   "Містичний роман про візит диявола до Москви, кохання та вічну боротьбу добра зі злом."],

  ["Маленький принц", :exupery, "Дитячі", 249, 299, 112, 1943, 25, "#2f5a7a",
   "malenkyi-prynts", "978-617-12-0021-9", "Видавництво Старого Лева", :hardcover, false,
   "Філософська казка про маленького принца, троянду та справжню сутність дружби."],

  ["Гаррі Поттер і філософський камінь", :rowling, "Фентезі", 389, 459, 320, 1997, 14, "#3a2f5a",
   "harri-potter", "978-617-12-0022-6", "А-БА-БА-ГА-ЛА-МА-ГА", :hardcover, true,
   "Перша книга про юного чарівника, що вступає до школи магії Гоґвортс."],

  ["Sapiens: Людина розумна", :harari, "Історія", 549, 649, 512, 2011, 10, "#4a5a3a",
   "sapiens", "978-617-12-0023-3", "Наш Формат", :hardcover, false,
   "Коротка історія людства: від перших мисливців до сучасних технологій."],

  ["Атомні звички", :clear, "Психологія", 399, 479, 320, 2018, 19, "#2f5a5a",
   "atomni-zvychky", "978-617-12-0024-0", "Наш Формат", :paperback, false,
   "Практична система формування корисних звичок і позбавлення від шкідливих."],

  ["Кобзар", :shevchenko, "Поезія", 299, 369, 288, 1840, 11, "#2a2a4a",
   "kobzar", "978-617-12-0025-7", "Фоліо", :hardcover, false,
   "Збірка поетичних творів Тараса Шевченка — від лірики до гострої соціальної сатири."]
]

# Скільки примірників уже продано (без скасованих замовлень). Це дозволяє
# повторно запускати сіди, не «накручуючи» залишок на складі.
sold_by_title = OrderItem.joins(:order, :book)
                         .where.not(orders: { status: Order.statuses[:cancelled] })
                         .group("books.title")
                         .sum(:quantity)

books.each do |title, author, category, price, old_price, pages, year, stock, color,
              cover_key, isbn, publisher, cover_type, featured, description|
  book = Book.find_or_initialize_by(title: title)
  book.author = authors.fetch(author)
  book.category = categories.fetch(category)
  book.price = price
  book.old_price = old_price
  book.pages = pages
  book.year = year
  book.stock = [stock - sold_by_title.fetch(title, 0), 0].max
  book.cover_color = color
  book.cover_key = cover_key
  book.isbn = isbn
  book.publisher = publisher
  book.language = "Українська"
  book.cover_type = cover_type
  book.featured = featured
  book.description = description
  book.save!
end

puts "Seed: #{Category.count} категорій, #{Author.count} авторів, #{Book.count} книг."

# Демонстраційні акаунти. У production адміністратор створюється лише за
# явно заданими ADMIN_EMAIL і ADMIN_PASSWORD — без пароля за замовчуванням.
admin_email = ENV["ADMIN_EMAIL"].to_s.strip.downcase.presence
admin_password = ENV["ADMIN_PASSWORD"].presence

if Rails.env.production?
  if admin_email && admin_password
    admin = User.find_or_initialize_by(email: admin_email)
    admin.name = "Адміністратор" if admin.name.blank?
    admin.role = :admin
    admin.password = admin_password
    admin.save!
  else
    admin = nil
    warn "Seed: ADMIN_EMAIL/ADMIN_PASSWORD не задані — адміністратора не створено."
  end
else
  admin = User.find_or_initialize_by(email: admin_email || "admin@bookstore.local")
  admin.name = "Адміністратор" if admin.name.blank?
  admin.role = :admin
  if admin.new_record? || admin_password
    admin.password = admin_password || "admin123"
  end
  admin.save!
end

# Демо-покупець і демо-замовлення — лише для development/test.
customer = nil
unless Rails.env.production?
  customer = User.find_or_initialize_by(email: "customer@bookstore.local")
  if customer.new_record?
    customer.name = "Демо-покупець"
    customer.password = "customer123"
    customer.role = :customer
    customer.save!
  end

  PromoCode.find_or_create_by!(code: "BOOK10") do |promo|
    promo.discount_percent = 10
    promo.minimum_total = 300
    promo.active = true
  end

  demo_reviews = [
    ["1984", 5, "Сильна антиутопія, яка не відпускає до останньої сторінки. Мова точна й похмуро красива."],
    ["Дюна", 4, "Масштабний світ і політика, але перші розділи вимагають уваги. Варто читати повільно."],
    ["Чистий код", 5, "Дуже практична книга: приклади одразу хочеться застосувати у власному проєкті."],
    ["Маленький принц", 5, "Казка для дорослих, яку варто перечитувати. Кожен раз знаходиш щось нове."]
  ]

  demo_reviews.each do |title, rating, body|
    book = Book.find_by(title: title)
    next unless book

    Review.find_or_create_by!(book: book, user: customer) do |review|
      review.rating = rating
      review.body = body
      review.approved = true
    end
  end
end

# Демонстраційні замовлення з різними статусами (створюються лише один раз).
if !Rails.env.production? && Order.none?
  demo_orders = [
    {
      user: customer, status: :completed, days_ago: 21,
      items: [["1984", 1], ["Дюна", 1], ["Маленький принц", 1]],
      customer_name: "Демо-покупець", email: "customer@bookstore.local",
      phone: "+380 50 111 22 33", address: "Київ, вул. Хрещатик, 10, кв. 5"
    },
    {
      user: customer, status: :shipped, days_ago: 6,
      items: [["Чистий код", 1], ["Атомні звички", 2]],
      customer_name: "Демо-покупець", email: "customer@bookstore.local",
      phone: "+380 50 111 22 33", address: "Київ, вул. Хрещатик, 10, кв. 5"
    },
    {
      user: nil, status: :pending, days_ago: 1,
      items: [["Маленький принц", 1], ["Кобзар", 1]],
      customer_name: "Олена Ковальчук", email: "olena@example.com",
      phone: "+380 67 555 44 33", address: "Львів, вул. Личаківська, 42"
    }
  ]

  demo_orders.each do |attrs|
    cart = Cart.new({ cart: {} })
    attrs[:items].each do |title, quantity|
      cart.add(Book.find_by!(title: title), quantity)
    end

    order = OrderPlacement.call(
      cart: cart,
      user: attrs[:user],
      attributes: {
        customer_name: attrs[:customer_name],
        email: attrs[:email],
        phone: attrs[:phone],
        address: attrs[:address]
      }
    )

    previous_status = order.status
    order.update!(
      status: attrs[:status],
      created_at: attrs[:days_ago].days.ago,
      updated_at: attrs[:days_ago].days.ago
    )

    if previous_status != order.status
      order.record_status_change!(
        from: previous_status,
        to: order.status,
        source: "system",
        note: "Демонстраційні дані"
      )
    end

    # Історія демо-замовлення має відповідати даті самого замовлення.
    demo_time = attrs[:days_ago].days.ago
    order.status_changes.update_all(created_at: demo_time, updated_at: demo_time)
  end
end

puts "Користувачів: #{User.count} (адмін: #{admin&.email || "не створено"}, покупець: #{customer&.email || "не створено"})."
puts "Промокодів: #{PromoCode.count}. Відгуків: #{Review.count} (схвалено: #{Review.approved.count})."
puts "Замовлень: #{Order.count} (#{Order.group(:status).count.map { |k, v| "#{Order::STATUS_LABELS[k]}: #{v}" }.join(", ")})."
