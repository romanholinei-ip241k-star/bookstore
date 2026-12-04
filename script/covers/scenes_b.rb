# Ілюстративні сцени для обкладинок (частина 2).
module Covers
  module_function

  def scene_tools(p, rng)
    s = +""
    12.times do |i|
      y = 70 + i * 55
      s << %(<line x1="0" y1="#{y}" x2="600" y2="#{y}" stroke="#d8b06a" stroke-width="1" opacity="0.1"/>)
    end
    10.times do |i|
      x = 60 + i * 55
      s << %(<line x1="#{x}" y1="0" x2="#{x}" y2="800" stroke="#d8b06a" stroke-width="1" opacity="0.1"/>)
    end
    s << gear(200, 300, 80, p[:accent])
    s << gear(340, 400, 58, p[:gold])
    s << gear(250, 520, 40, p[:accent])
    s << %(<rect x="360" y="560" width="190" height="40" rx="6" fill="#e8d8b8" opacity="0.85" transform="rotate(-12 455 580)"/>)
    8.times do |i|
      s << %(<line x1="#{375 + i * 22}" y1="565" x2="#{375 + i * 22}" y2="585" stroke="#5a4a2b" stroke-width="2" transform="rotate(-12 455 580)" opacity="0.7"/>)
    end
    s << %(<path d="M150 620 L210 500 L270 620" stroke="#e8d8b8" stroke-width="8" fill="none" stroke-linejoin="round"/>)
    s << %(<circle cx="210" cy="500" r="12" fill="#e8d8b8"/>)
    s << %(<path d="M150 620 L210 500" stroke="#d8b06a" stroke-width="3" opacity="0.7"/>)
    s
  end

  def scene_gem(p, rng)
    s = +""
    s << %(<circle cx="300" cy="360" r="230" fill="url(#glow)" opacity="0.9"/>)
    s << %(<polygon points="300,180 430,300 390,500 210,500 170,300" fill="#8e0f2a"/>)
    s << %(<polygon points="300,180 430,300 300,360" fill="#d21f3c"/>)
    s << %(<polygon points="300,180 170,300 300,360" fill="#f0435c"/>)
    s << %(<polygon points="300,360 430,300 390,500" fill="#a81230"/>)
    s << %(<polygon points="300,360 170,300 210,500" fill="#c2183a"/>)
    s << %(<polygon points="210,500 390,500 300,560" fill="#7a0c22"/>)
    s << %(<polygon points="300,180 430,300 390,500 300,560 210,500 170,300" fill="none" stroke="#ffd9df" stroke-width="2" opacity="0.6"/>)
    s << sparkle(430, 240, 22, "#ffffff", op: 0.9)
    s << sparkle(190, 420, 14, "#ffd9df", op: 0.8)
    s << sparkle(360, 600, 10, "#ffffff", op: 0.7)
    s << stars(rng, 40, max_y: 700, color: p[:star], max_op: 0.5)
    s
  end

  def scene_mountains(p, rng)
    s = +""
    s << %(<circle cx="430" cy="220" r="180" fill="url(#glow)" opacity="0.8"/>)
    s << %(<circle cx="430" cy="220" r="74" fill="#f5d98a" opacity="0.9"/>)
    s << stars(rng, 30, max_y: 300, color: p[:star], max_op: 0.4)
    s << %(<path d="M0 600 L100 420 L190 520 L290 340 L390 500 L480 400 L600 560 L600 800 L0 800 Z" fill="#3b4a32"/>)
    s << %(<path d="M0 680 L120 540 L230 640 L340 500 L450 620 L550 540 L600 590 L600 800 L0 800 Z" fill="#2a3624"/>)
    s << %(<path d="M0 750 C 150 700, 300 730, 450 700 C 520 686, 570 700, 600 690 L600 800 L0 800 Z" fill="#1b2418"/>)
    s << person(250, 600, 90, "#0d130b")
    s << person(300, 610, 84, "#0d130b")
    s << person(350, 600, 90, "#0d130b")
    [[250, 600], [300, 610], [350, 600]].each do |x, y|
      s << %(<line x1="#{x + 10}" y1="#{y + 10}" x2="#{x + 34}" y2="#{y - 70}" stroke="#0d130b" stroke-width="4"/>)
    end
    s << %(<path d="M120 200 q 12 -12 24 0 q 12 -12 24 0" stroke="#0d130b" stroke-width="3" fill="none" opacity="0.6"/>)
    s
  end

  def scene_field(p, rng)
    s = +""
    s << %(<circle cx="440" cy="180" r="150" fill="url(#glow)" opacity="0.8"/>)
    s << %(<circle cx="440" cy="180" r="62" fill="#f5d98a" opacity="0.9"/>)
    s << %(<path d="M0 520 C 140 470, 260 500, 380 480 C 480 464, 540 490, 600 480 L600 800 L0 800 Z" fill="#8a6a2f"/>)
    s << %(<path d="M0 600 C 160 550, 320 600, 480 560 C 540 546, 570 560, 600 550 L600 800 L0 800 Z" fill="#6d5122"/>)
    s << %(<rect x="120" y="470" width="70" height="50" fill="#4a3620"/>)
    s << %(<polygon points="110,470 155,430 200,470" fill="#3a2a18"/>)
    s << %(<rect x="205" y="485" width="54" height="40" fill="#4a3620"/>)
    s << %(<polygon points="198,485 232,455 266,485" fill="#3a2a18"/>)
    s << %(<rect x="140" y="490" width="12" height="12" fill="#f5d98a" opacity="0.8"/>)
    40.times do |i|
      x = 20 + i * 15
      y = 700 + rng.rand(-20..20)
      s << %(<line x1="#{x}" y1="#{y}" x2="#{x + rng.rand(-6..6)}" y2="#{y - rng.rand(40..80)}" stroke="#d8b06a" stroke-width="2" opacity="0.6"/>)
    end
    s << person(300, 620, 70, "#1b140c")
    s << person(350, 630, 66, "#1b140c")
    s << %(<path d="M160 250 q 10 -10 20 0 q 10 -10 20 0" stroke="#1b140c" stroke-width="3" fill="none" opacity="0.5"/>)
    s << %(<path d="M220 220 q 8 -8 16 0 q 8 -8 16 0" stroke="#1b140c" stroke-width="2.5" fill="none" opacity="0.5"/>)
    s
  end

  def scene_rails(p, rng)
    s = +""
    s << stars(rng, 40, max_y: 400, color: p[:star], max_op: 0.4)
    s << %(<path d="M210 800 L285 380" stroke="#d8d2c4" stroke-width="10" opacity="0.7"/>)
    s << %(<path d="M390 800 L315 380" stroke="#d8d2c4" stroke-width="10" opacity="0.7"/>)
    8.times do |i|
      t = i / 8.0
      y = (800 - t * 420).round(1)
      x1 = (210 + t * 75).round(1)
      x2 = (390 - t * 75).round(1)
      s << %(<line x1="#{x1}" y1="#{y}" x2="#{x2}" y2="#{y}" stroke="#8a7a5a" stroke-width="6" opacity="0.6"/>)
    end
    s << %(<circle cx="300" cy="380" r="150" fill="url(#glow)" opacity="0.8"/>)
    s << %(<polygon points="300,240 360,300 335,400 265,400 240,300" fill="#c2183a"/>)
    s << %(<polygon points="300,240 360,300 300,330" fill="#f0435c"/>)
    s << %(<polygon points="300,240 240,300 300,330" fill="#e02a48"/>)
    s << %(<polygon points="300,330 360,300 335,400" fill="#a81230"/>)
    s << %(<polygon points="300,330 240,300 265,400" fill="#8e0f2a"/>)
    s << %(<rect x="170" y="470" width="260" height="170" rx="12" fill="#101820" opacity="0.9"/>)
    s << %(<rect x="170" y="470" width="260" height="170" rx="12" fill="none" stroke="#e8b45a" stroke-width="3" opacity="0.7"/>)
    s << %(<circle cx="190" cy="490" r="5" fill="#f0435c"/><circle cx="208" cy="490" r="5" fill="#e8b45a"/><circle cx="226" cy="490" r="5" fill="#4f9f5a"/>)
    4.times do |i|
      s << %(<rect x="190" y="#{515 + i * 24}" width="#{rng.rand(80..210)}" height="7" rx="3.5" fill="#9fd8ff" opacity="#{rng.rand(0.2..0.5).round(2)}"/>)
    end
    s
  end

  def scene_cat(p, rng)
    s = +""
    s << moon(450, 160, 54, "#f3e6c4", p[:glow])
    s << stars(rng, 70, max_y: 450, color: p[:star])
    s << city_skyline(rng, 640, "#141020", "#e8b45a", max_h: 200)
    s << %(<path d="M0 660 L600 660 L600 800 L0 800 Z" fill="#0d0a14"/>)
    s << %(<ellipse cx="300" cy="650" rx="46" ry="40" fill="#0a0810"/>)
    s << %(<circle cx="300" cy="610" r="30" fill="#0a0810"/>)
    s << %(<polygon points="278,592 284,560 300,584" fill="#0a0810"/>)
    s << %(<polygon points="322,592 316,560 300,584" fill="#0a0810"/>)
    s << %(<circle cx="290" cy="606" r="5" fill="#6fe08a"/>)
    s << %(<circle cx="310" cy="606" r="5" fill="#6fe08a"/>)
    s << %(<path d="M340 680 q 40 -20 30 -60" stroke="#0a0810" stroke-width="10" fill="none" stroke-linecap="round"/>)
    s << %(<line x1="90" y1="250" x2="170" y2="230" stroke="#0a0810" stroke-width="4"/>)
    s << %(<circle cx="130" cy="228" r="9" fill="#0a0810"/>)
    s << %(<path d="M130 237 L124 260 L138 260 Z" fill="#0a0810"/>)
    s
  end

  def scene_asteroid(p, rng)
    s = +""
    s << stars(rng, 120, max_y: 700, color: p[:star])
    s << moon(120, 150, 30, "#f3e6c4", p[:glow])
    s << %(<circle cx="300" cy="640" r="150" fill="#6d4a2a"/>)
    s << %(<circle cx="300" cy="640" r="150" fill="none" stroke="#c9a24a" stroke-width="3" opacity="0.4"/>)
    s << person(300, 480, 110, "#1b140c")
    s << %(<path d="M300 500 q 40 10 60 -10" stroke="#e8b45a" stroke-width="6" fill="none"/>)
    s << %(<path d="M380 620 q 30 -60 60 0" fill="none" stroke="#bfe9ff" stroke-width="3" opacity="0.8"/>)
    s << %(<line x1="410" y1="620" x2="410" y2="580" stroke="#3d5a35" stroke-width="4"/>)
    s << %(<circle cx="410" cy="575" r="10" fill="#d21f3c"/>)
    s << %(<path d="M180 700 L210 650 L240 700 Z" fill="#3a2414"/>)
    s << %(<path d="M205 660 q 5 -20 10 0" stroke="#e8b45a" stroke-width="3" fill="none" opacity="0.7"/>)
    s
  end

  def scene_castle(p, rng)
    s = +""
    s << moon(460, 150, 48, "#eef3ff", p[:glow])
    s << stars(rng, 90, max_y: 600, color: p[:star])
    s << %(<path d="M0 700 L120 620 L240 680 L360 600 L480 660 L600 610 L600 800 L0 800 Z" fill="#141020"/>)
    s << %(<rect x="220" y="470" width="170" height="180" fill="#1b1530"/>)
    s << %(<rect x="200" y="430" width="60" height="220" fill="#1b1530"/>)
    s << %(<rect x="350" y="430" width="60" height="220" fill="#1b1530"/>)
    s << %(<polygon points="200,430 230,380 260,430" fill="#1b1530"/>)
    s << %(<polygon points="350,430 380,380 410,430" fill="#1b1530"/>)
    s << %(<polygon points="220,470 305,400 390,470" fill="#1b1530"/>)
    s << %(<rect x="286" y="560" width="38" height="90" rx="18" fill="#e8b45a" opacity="0.8"/>)
    [220, 250, 370, 390].each do |x|
      s << %(<rect x="#{x}" y="470" width="10" height="18" fill="#e8b45a" opacity="0.7"/>)
    end
    s << %(<ellipse cx="150" cy="360" rx="16" ry="20" fill="#0d0a14"/>)
    s << %(<circle cx="144" cy="356" r="4" fill="#e8b45a"/>)
    s << %(<circle cx="156" cy="356" r="4" fill="#e8b45a"/>)
    s << %(<path d="M134 380 q 16 10 32 0" stroke="#0d0a14" stroke-width="3" fill="none"/>)
    s << sparkle(330, 340, 12, "#e8b45a", op: 0.8)
    s << sparkle(400, 300, 8, "#ffffff", op: 0.7)
    s
  end

  def scene_evolution(p, rng)
    s = +""
    s << stars(rng, 30, max_y: 300, color: p[:star], max_op: 0.4)
    s << %(<path d="M80 200 C 140 300, 20 400, 80 500 C 140 600, 20 700, 80 800" stroke="#2f6b6b" stroke-width="5" fill="none" opacity="0.5"/>)
    s << %(<path d="M120 200 C 60 300, 180 400, 120 500 C 60 600, 180 700, 120 800" stroke="#2f6b6b" stroke-width="5" fill="none" opacity="0.5"/>)
    8.times do |i|
      y = 240 + i * 68
      s << %(<line x1="70" y1="#{y}" x2="130" y2="#{y}" stroke="#2f6b6b" stroke-width="3" opacity="0.3"/>)
    end
    s << %(<path d="M200 700 q 10 -60 40 -60 q 30 0 30 40 l -10 20 q 20 10 20 40 l 0 60 l -20 0 l 0 -40 l -30 0 l 0 40 l -20 0 l 0 -60 q 0 -20 10 -30" fill="#1b2a2e"/>)
    s << person(330, 560, 130, "#1b2a2e")
    s << person(430, 520, 150, "#1b2a2e")
    s << person(520, 540, 160, "#1b2a2e")
    s << %(<path d="M180 740 L560 740" stroke="#2f6b6b" stroke-width="3" opacity="0.4"/>)
    s
  end

  def scene_stairs(p, rng)
    s = +""
    s << %(<circle cx="450" cy="180" r="160" fill="url(#glow)" opacity="0.8"/>)
    s << %(<circle cx="450" cy="180" r="64" fill="#f5d98a" opacity="0.9"/>)
    s << %(<path d="M60 760 H180 V700 H280 V630 H380 V550 H480 V470 H560 V760 Z" fill="#1b2a2e"/>)
    s << %(<path d="M60 760 H180 V700 H280 V630 H380 V550 H480 V470 H560" fill="none" stroke="#e8b45a" stroke-width="4" opacity="0.6"/>)
    s << person(500, 400, 70, "#0d1719")
    s << %(<path d="M140 520 a 70 70 0 1 1 20 50" fill="none" stroke="#e8b45a" stroke-width="5" opacity="0.6"/>)
    s << %(<polygon points="150,565 170,575 150,590" fill="#e8b45a" opacity="0.7"/>)
    s << stars(rng, 40, max_y: 400, color: p[:star], max_op: 0.4)
    s
  end

  def scene_bandura(p, rng)
    s = +""
    s << moon(450, 150, 54, "#f3e6c4", p[:glow])
    s << stars(rng, 100, max_y: 600, color: p[:star])
    s << %(<path d="M0 680 C 150 640, 300 670, 450 650 C 520 640, 560 650, 600 645 L600 800 L0 800 Z" fill="#1b2418"/>)
    s << %(<line x1="120" y1="680" x2="120" y2="420" stroke="#0d130b" stroke-width="12"/>)
    s << %(<path d="M120 420 C 60 440, 40 520, 50 600 M120 420 C 180 440, 200 520, 190 600 M120 420 C 90 430, 80 500, 85 560 M120 420 C 150 430, 160 500, 155 560" stroke="#0d130b" stroke-width="4" fill="none" opacity="0.8"/>)
    s << %(<circle cx="360" cy="560" r="26" fill="#0d130b"/>)
    s << %(<path d="M360 586 q 30 20 30 70 l -60 0 q 0 -50 30 -70" fill="#0d130b"/>)
    s << %(<ellipse cx="360" cy="650" rx="60" ry="34" fill="#0d130b"/>)
    s << %(<ellipse cx="360" cy="650" rx="40" ry="20" fill="#3a2a18"/>)
    s << %(<line x1="330" y1="630" x2="390" y2="670" stroke="#c9a24a" stroke-width="3" opacity="0.7"/>)
    s << %(<line x1="390" y1="630" x2="330" y2="670" stroke="#c9a24a" stroke-width="3" opacity="0.7"/>)
    24.times do |i|
      x = 420 + i * 8
      y = 720 + rng.rand(-10..10)
      s << %(<line x1="#{x}" y1="#{y}" x2="#{x}" y2="#{y - rng.rand(30..60)}" stroke="#c9a24a" stroke-width="2" opacity="0.5"/>)
    end
    s
  end
end
