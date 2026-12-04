#!/usr/bin/env ruby
# Генерує SVG-обкладинки для книг і фон-банер.
# Запуск: ruby script/generate_covers.rb
require "fileutils"
require "zlib"
require_relative "covers/helpers"
require_relative "covers/scenes_a"
require_relative "covers/scenes_b"
require_relative "covers/hero"

ROOT = File.expand_path("..", __dir__)
OUT = File.join(ROOT, "app/assets/images/covers")
FileUtils.mkdir_p(OUT)

DEFAULT = {
  bg1: "#1b2a2e", bg2: "#0b1113", ink: "#0d1719", ink2: "#060b0c",
  accent: "#d8a24a", gold: "#d8a24a", star: "#ffffff", glow: "#d8a24a", window: "#f5c451"
}.freeze

BOOKS = {
  "1984" => { scene: :eye, p: { bg1: "#3a0d0d", bg2: "#120808", ink: "#1a1412", ink2: "#0b0808", accent: "#d23b2f", glow: "#d23b2f", window: "#f0b45a" } },
  "kolhosp-tvaryn" => { scene: :barn, p: { bg1: "#3a1f14", bg2: "#10160f", ink: "#1d2418", ink2: "#10160f", accent: "#c0392b", glow: "#c0392b" } },
  "volodar-persteniv" => { scene: :ring, p: { bg1: "#17352a", bg2: "#07120d", ink: "#0c1410", ink2: "#060b08", accent: "#d8a24a", gold: "#f5c451", star: "#fff3c4", glow: "#f5c451" } },
  "hobit" => { scene: :hobbit, p: { bg1: "#2f4a2c", bg2: "#0f1a0d", ink: "#16240f", ink2: "#0a1208", accent: "#e8b45a", glow: "#f5c451" } },
  "narnia" => { scene: :narnia, p: { bg1: "#1b2a3a", bg2: "#0a1018", ink: "#101820", ink2: "#080c12", accent: "#9fd8ff", gold: "#d8e8f2", star: "#ffffff", glow: "#bfe9ff", window: "#f5d98a" } },
  "duna" => { scene: :desert, p: { bg1: "#8a4b24", bg2: "#2a1409", ink: "#4e2612", ink2: "#2a1409", accent: "#f5c451", gold: "#e8b45a", star: "#f3d9a4", glow: "#f5c451" } },
  "ya-robot" => { scene: :robot, p: { bg1: "#123a3a", bg2: "#081414", ink: "#0d1719", ink2: "#08100f", accent: "#f28c38", glow: "#f28c38", star: "#dff3ff" } },
  "fundatsiia" => { scene: :space, p: { bg1: "#1b2a4a", bg2: "#070b14", ink: "#0d1420", ink2: "#070b12", accent: "#e8b45a", gold: "#f5c451", star: "#ffffff", glow: "#e8b45a" } },
  "skhidnyi-ekspres" => { scene: :train, p: { bg1: "#3a1420", bg2: "#0d0a18", ink: "#1b1530", ink2: "#0d0a14", accent: "#e8b45a", star: "#f3e6c4", glow: "#e8b45a", window: "#f5d98a" } },
  "i-ne-lyshylos-zhodnoho" => { scene: :island, p: { bg1: "#123a3a", bg2: "#061014", ink: "#1b1f1f", ink2: "#0d1212", accent: "#6fd0d0", gold: "#9fd8d8", star: "#bfe9ff", glow: "#6fd0d0", window: "#f5d98a" } },
  "sherlock-holmes" => { scene: :detective, p: { bg1: "#2a2a1a", bg2: "#0d120c", ink: "#1b1f1a", ink2: "#0d130b", accent: "#e8b45a", star: "#f3e6c4", glow: "#f5c451" } },
  "kosmos" => { scene: :space, p: { bg1: "#2a1b4a", bg2: "#070714", ink: "#0d0a1a", ink2: "#07050d", accent: "#b98cff", gold: "#e8b45a", star: "#ffffff", glow: "#b98cff" } },
  "korotka-istoriia-chasu" => { scene: :time, p: { bg1: "#101a3a", bg2: "#05060a", ink: "#0d0a14", ink2: "#05060a", accent: "#e8b45a", gold: "#f5c451", star: "#ffffff", glow: "#e8b45a" } },
  "chystyi-kod" => { scene: :code, p: { bg1: "#0d1f3a", bg2: "#050a12", ink: "#0a1420", ink2: "#050a12", accent: "#4f9fd8", gold: "#bfe9ff", star: "#ffffff", glow: "#6bb8e8", window: "#9fd8ff" } },
  "prohramist-prahmatyk" => { scene: :tools, p: { bg1: "#3a2a1a", bg2: "#120d08", ink: "#2a1f14", ink2: "#120d08", accent: "#d8a24a", gold: "#e8d8b8", star: "#f3e6c4", glow: "#d8a24a", window: "#f5d98a" } },
  "ruby" => { scene: :gem, p: { bg1: "#2a0a12", bg2: "#0d0508", ink: "#1a0a10", ink2: "#0d0508", accent: "#d21f3c", gold: "#e8b45a", star: "#ffd9df", glow: "#d21f3c" } },
  "zakhar-berkut" => { scene: :mountains, p: { bg1: "#2f4a2c", bg2: "#0d140a", ink: "#1b2418", ink2: "#0d130b", accent: "#f5c451", gold: "#e8b45a", star: "#f3e6c4", glow: "#f5c451" } },
  "zemlia" => { scene: :field, p: { bg1: "#8a6a2f", bg2: "#1b2418", ink: "#4a3620", ink2: "#1b140c", accent: "#f5c451", gold: "#e8b45a", star: "#f3e6c4", glow: "#f5c451", window: "#f5d98a" } },
  "rails-book" => { scene: :rails, p: { bg1: "#2a0a12", bg2: "#0d1420", ink: "#1b1530", ink2: "#0d0a14", accent: "#d21f3c", gold: "#e8b45a", star: "#dff3ff", glow: "#d21f3c", window: "#9fd8ff" } },
  "maiser-i-marharyta" => { scene: :cat, p: { bg1: "#1b1030", bg2: "#07050d", ink: "#0d0a14", ink2: "#07050d", accent: "#e8b45a", star: "#f3e6c4", glow: "#e8b45a", window: "#e8b45a" } },
  "malenkyi-prynts" => { scene: :asteroid, p: { bg1: "#1b2a4a", bg2: "#070b14", ink: "#1b140c", ink2: "#0d0a14", accent: "#f5c451", gold: "#e8b45a", star: "#ffffff", glow: "#f5c451", window: "#f5d98a" } },
  "harri-potter" => { scene: :castle, p: { bg1: "#1b1530", bg2: "#07050d", ink: "#141020", ink2: "#0d0a14", accent: "#e8b45a", gold: "#f5c451", star: "#ffffff", glow: "#e8b45a" } },
  "sapiens" => { scene: :evolution, p: { bg1: "#2a3a3a", bg2: "#0d1414", ink: "#1b2a2e", ink2: "#0d1719", accent: "#e8b45a", star: "#f3e6c4", glow: "#e8b45a", window: "#f5d98a" } },
  "atomni-zvychky" => { scene: :stairs, p: { bg1: "#123a3a", bg2: "#0a1414", ink: "#1b2a2e", ink2: "#0d1719", accent: "#f28c38", star: "#dff3ff", glow: "#f28c38" } },
  "kobzar" => { scene: :bandura, p: { bg1: "#101a3a", bg2: "#07050d", ink: "#1b2418", ink2: "#0d130b", accent: "#e8b45a", gold: "#f5c451", star: "#f3e6c4", glow: "#e8b45a", window: "#f5d98a" } }
}.freeze

BOOKS.each do |slug, cfg|
  palette = DEFAULT.merge(cfg[:p])
  body = Covers.send("scene_#{cfg[:scene]}", palette, Random.new(Zlib.crc32(slug)))
  svg = Covers.cover_svg(palette, body)
  File.write(File.join(OUT, "#{slug}.svg"), svg)
  puts "  ✓ #{slug}.svg (#{svg.bytesize} B)"
end

File.write(File.join(ROOT, "app/assets/images/hero-bookshelf.svg"), Covers.hero_svg)
puts "  ✓ hero-bookshelf.svg"
puts "Готово: #{BOOKS.size} обкладинок + банер."
