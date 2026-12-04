# Широкий фон-банер із книжковими полицями для головної сторінки.
module Covers
  module_function

  def hero_svg
    rng = Random.new(20_261_202)
    books = +""
    3.times do |row|
      base = 150 + row * 150
      books << %(<rect x="0" y="#{base}" width="1600" height="16" fill="#2a1a10"/>)
      books << %(<rect x="0" y="#{base + 16}" width="1600" height="6" fill="#e8b45a" opacity="0.18"/>)
      x = 16
      while x < 1584
        w = rng.rand(14..34)
        h = rng.rand(72..122)
        color = ["#7a2f24", "#2f4a3a", "#2d3e5e", "#6b2b4a", "#8a6a2f", "#4a6fa5", "#5a4a2b", "#33333d", "#3d6b3a", "#a52a2a"].sample(random: rng)
        y = base - h
        books << %(<rect x="#{x}" y="#{y}" width="#{w}" height="#{h}" fill="#{color}" rx="2"/>)
        books << %(<line x1="#{x + 4}" y1="#{y + 10}" x2="#{x + 4}" y2="#{y + h - 10}" stroke="#e8d8b8" stroke-width="1" opacity="0.22"/>)
        books << %(<rect x="#{x + (w / 2) - 3}" y="#{y + (h / 2) - 9}" width="6" height="18" fill="#e8b45a" opacity="0.55"/>)
        books << %(<line x1="#{x}" y1="#{y + h - 8}" x2="#{x + w}" y2="#{y + h - 8}" stroke="#000" stroke-width="2" opacity="0.25"/>)
        x += w + rng.rand(2..8)
      end
    end

    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 520" width="1600" height="520" preserveAspectRatio="xMidYMid slice" role="img">
        <defs>
          <linearGradient id="hb" x1="0" y1="0" x2="0.8" y2="1">
            <stop offset="0" stop-color="#3a2414"/>
            <stop offset="0.55" stop-color="#1b120a"/>
            <stop offset="1" stop-color="#0a0704"/>
          </linearGradient>
          <radialGradient id="hl" cx="28%" cy="18%" r="62%">
            <stop offset="0" stop-color="#f5c451" stop-opacity="0.45"/>
            <stop offset="0.55" stop-color="#f5c451" stop-opacity="0.08"/>
            <stop offset="1" stop-color="#000" stop-opacity="0"/>
          </radialGradient>
          <radialGradient id="hv" cx="50%" cy="45%" r="78%">
            <stop offset="50%" stop-color="#000" stop-opacity="0"/>
            <stop offset="100%" stop-color="#000" stop-opacity="0.72"/>
          </radialGradient>
        </defs>
        <rect width="1600" height="520" fill="url(#hb)"/>
        #{books}
        <rect width="1600" height="520" fill="url(#hl)"/>
        <rect width="1600" height="520" fill="url(#hv)"/>
      </svg>
    SVG
  end
end
