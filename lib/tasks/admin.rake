namespace :admin do
  desc "Створити або оновити адміністратора з ADMIN_EMAIL і ADMIN_PASSWORD"
  task ensure: :environment do
    email = ENV["ADMIN_EMAIL"].to_s.strip.downcase.presence
    password = ENV["ADMIN_PASSWORD"].presence

    unless email && password
      warn "admin:ensure — ADMIN_EMAIL/ADMIN_PASSWORD не задані, адміністратора не змінено."
      next
    end

    admin = User.find_or_initialize_by(email: email)
    admin.name = "Адміністратор" if admin.name.blank?
    admin.role = :admin
    admin.password = password
    admin.save!

    puts "admin:ensure — адміністратор готовий: #{email}"
  end
end
