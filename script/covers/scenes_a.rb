# Ілюстративні сцени для обкладинок (частина 1).
module Covers
  module_function

  def scene_eye(p, rng)
    s = +""
    s << stars(rng, 50, max_y: 360, color: p[:star], max_op: 0.5)
    s << %(<polygon points="300,300 -120,800 220,800" fill="#{p[:accent]}" opacity="0.07"/>)
    s << %(<polygon points="300,300 720,800 380,800" fill="#{p[:accent]}" opacity="0.07"/>)
    s << %(<ellipse cx="300" cy="285" rx="215" ry="122" fill="#e9e3d7" opacity="0.95"/>)
    s << %(<ellipse cx="300" cy="285" rx="215" ry="122" fill="none" stroke="#{p[:gold]}" stroke-width="4" opacity="0.75"/>)
    s << %(<circle cx="300" cy="285" r="94" fill="#171512"/>)
    s << %(<circle cx="300" cy="285" r="94" fill="none" stroke="#{p[:accent]}" stroke-width="7" opacity="0.85"/>)
    s << %(<circle cx="300" cy="285" r="44" fill="#050505"/>)
    s << %(<circle cx="272" cy="255" r="16" fill="#fff" opacity="0.45"/>)
    12.times do |i|
      a = i * Math::PI / 6
      x1 = (300 + Math.cos(a) * 232).round(1)
      y1 = (285 + Math.sin(a) * 136).round(1)
      x2 = (300 + Math.cos(a) * 292).round(1)
      y2 = (285 + Math.sin(a) * 182).round(1)
      s << %(<line x1="#{x1}" y1="#{y1}" x2="#{x2}" y2="#{y2}" stroke="#{p[:accent]}" stroke-width="2" opacity="0.2"/>)
    end
    s << city_skyline(rng, 660, p[:ink], p[:window], max_h: 180)
    s << person(300, 690, 52, p[:ink2])
    s
  end

  def scene_barn(p, rng)
    s = +""
    s << %(<circle cx="470" cy="150" r="120" fill="url(#glow)" opacity="0.5"/>)
    s << %(<path d="M0 560 C 120 520, 220 540, 320 560 C 430 582, 520 550, 600 570 L600 800 L0 800 Z" fill="#2a3324"/>)
    s << %(<rect x="180" y="420" width="240" height="170" fill="#7a2f24"/>)
    s << %(<polygon points="160,420 300,330 440,420" fill="#5a2119"/>)
    s << %(<rect x="270" y="500" width="60" height="90" fill="#2a1a14"/>)
    s << %(<line x1="300" y1="500" x2="300" y2="590" stroke="#c9a24a" stroke-width="3" opacity="0.6"/>)
    s << %(<rect x="200" y="455" width="40" height="34" fill="#e7c46a" opacity="0.75"/>)
    s << %(<rect x="360" y="455" width="40" height="34" fill="#e7c46a" opacity="0.75"/>)
    s << %(<line x1="500" y1="560" x2="500" y2="380" stroke="#2a2018" stroke-width="8"/>)
    s << %(<circle cx="500" cy="380" r="8" fill="#2a2018"/>)
    4.times do |i|
      a = i * Math::PI / 2 + Math::PI / 4
      x = (500 + Math.cos(a) * 48).round(1)
      y = (380 + Math.sin(a) * 48).round(1)
      s << %(<line x1="500" y1="380" x2="#{x}" y2="#{y}" stroke="#2a2018" stroke-width="5"/>)
    end
    s << %(<ellipse cx="150" cy="600" rx="42" ry="24" fill="#1d2418"/>)
    s << %(<circle cx="192" cy="590" r="16" fill="#1d2418"/>)
    s << %(<line x1="120" y1="618" x2="120" y2="640" stroke="#1d2418" stroke-width="6"/>)
    s << %(<line x1="175" y1="618" x2="175" y2="640" stroke="#1d2418" stroke-width="6"/>)
    s << %(<ellipse cx="420" cy="620" rx="30" ry="20" fill="#1d2418"/>)
    s << %(<circle cx="447" cy="608" r="11" fill="#1d2418"/>)
    s << %(<line x1="405" y1="636" x2="405" y2="652" stroke="#1d2418" stroke-width="5"/>)
    s << %(<line x1="435" y1="636" x2="435" y2="652" stroke="#1d2418" stroke-width="5"/>)
    s << stars(rng, 30, max_y: 300, color: p[:star], max_op: 0.4)
    s
  end

  def scene_ring(p, rng)
    s = +""
    s << moon(455, 150, 46, "#f1e4c0", p[:glow])
    s << stars(rng, 60, max_y: 420, color: p[:star])
    s << %(<path d="M0 560 L90 430 L170 500 L260 360 L340 470 L430 390 L520 490 L600 420 L600 800 L0 800 Z" fill="#1b2a24"/>)
    s << %(<path d="M0 640 L110 520 L200 590 L300 470 L400 580 L500 500 L600 570 L600 800 L0 800 Z" fill="#132019"/>)
    s << %(<path d="M0 720 C 150 660, 300 700, 450 670 C 520 656, 560 670, 600 660 L600 800 L0 800 Z" fill="#0c1410"/>)
    s << %(<circle cx="300" cy="560" r="120" fill="url(#glow)" opacity="0.7"/>)
    s << %(<ellipse cx="300" cy="560" rx="86" ry="86" fill="none" stroke="#f5c451" stroke-width="12"/>)
    s << %(<ellipse cx="300" cy="560" rx="86" ry="86" fill="none" stroke="#fff3c4" stroke-width="3" opacity="0.8"/>)
    s << %(<ellipse cx="300" cy="560" rx="120" ry="34" fill="none" stroke="#f5c451" stroke-width="3" opacity="0.45" transform="rotate(-18 300 560)"/>)
    s << person(300, 660, 70, "#0a0f0c")
    s
  end

  def scene_hobbit(p, rng)
    s = +""
    s << stars(rng, 30, max_y: 260, color: p[:star], max_op: 0.4)
    s << %(<path d="M0 470 C 150 380, 300 420, 600 360 L600 800 L0 800 Z" fill="#2f4a2c"/>)
    s << %(<path d="M0 620 C 160 540, 330 590, 600 500 L600 800 L0 800 Z" fill="#243a22"/>)
    s << %(<circle cx="300" cy="560" r="92" fill="#3d5a35"/>)
    s << %(<circle cx="300" cy="560" r="92" fill="none" stroke="#c9a24a" stroke-width="6"/>)
    s << %(<circle cx="300" cy="560" r="72" fill="#2a4026"/>)
    s << %(<circle cx="300" cy="560" r="72" fill="none" stroke="#8f6b2c" stroke-width="2" opacity="0.7"/>)
    s << %(<circle cx="300" cy="560" r="8" fill="#e7c46a"/>)
    s << %(<path d="M300 652 L300 760" stroke="#c9a24a" stroke-width="10" opacity="0.5"/>)
    s << %(<circle cx="455" cy="520" r="60" fill="url(#glow)" opacity="0.8"/>)
    s << %(<rect x="448" y="520" width="14" height="110" fill="#2a2018"/>)
    s << %(<rect x="438" y="500" width="34" height="30" rx="6" fill="#f5c451" opacity="0.9"/>)
    s << pine(100, 700, 180, "#16240f")
    s << pine(520, 720, 150, "#16240f")
    s << %(<ellipse cx="420" cy="250" rx="70" ry="22" fill="#c9c2b4" opacity="0.18" filter="url(#soft)"/>)
    s
  end

  def scene_narnia(p, rng)
    s = +""
    s << moon(470, 140, 38, "#eef3ff", p[:glow])
    s << stars(rng, 50, max_y: 360, color: p[:star])
    s << %(<path d="M0 650 C 120 600, 260 640, 380 610 C 480 586, 540 610, 600 600 L600 800 L0 800 Z" fill="#dfe8f2" opacity="0.9"/>)
    [60, 140, 220, 380, 470, 545].each_with_index do |x, i|
      s << pine(x, 690 + (i % 3) * 10, 170 + (i % 4) * 30, "#1b2a3a")
    end
    s << %(<circle cx="300" cy="420" r="90" fill="url(#glow)" opacity="0.85"/>)
    s << %(<rect x="296" y="430" width="8" height="250" fill="#1b1f26"/>)
    s << %(<rect x="282" y="400" width="36" height="42" rx="6" fill="#f5d98a"/>)
    s << %(<rect x="282" y="400" width="36" height="42" rx="6" fill="none" stroke="#1b1f26" stroke-width="4"/>)
    s << %(<ellipse cx="430" cy="640" rx="58" ry="30" fill="#101820"/>)
    s << %(<circle cx="486" cy="620" r="26" fill="#101820"/>)
    s << %(<circle cx="486" cy="620" r="36" fill="none" stroke="#101820" stroke-width="10"/>)
    s << %(<line x1="400" y1="662" x2="400" y2="690" stroke="#101820" stroke-width="8"/>)
    s << %(<line x1="450" y1="662" x2="450" y2="690" stroke="#101820" stroke-width="8"/>)
    s << snow(rng, 80)
    s
  end

  def scene_desert(p, rng)
    s = +""
    s << stars(rng, 70, max_y: 380, color: p[:star])
    s << moon(150, 150, 44, "#f3d9a4", p[:glow])
    s << moon(250, 210, 22, "#e8c27a", p[:glow])
    s << %(<path d="M0 560 C 120 500, 260 540, 380 520 C 480 504, 540 530, 600 520 L600 800 L0 800 Z" fill="#8a4b24"/>)
    s << %(<path d="M0 640 C 150 580, 300 630, 430 600 C 520 578, 560 600, 600 590 L600 800 L0 800 Z" fill="#6d3819"/>)
    s << %(<path d="M0 720 C 180 680, 340 720, 500 690 C 550 680, 580 690, 600 685 L600 800 L0 800 Z" fill="#4e2612"/>)
    s << %(<path d="M640 790 C 540 650, 520 500, 420 470 C 340 446, 300 520, 300 630" stroke="#2a1409" stroke-width="86" fill="none" stroke-linecap="round" opacity="0.9"/>)
    s << %(<path d="M640 790 C 540 650, 520 500, 420 470 C 340 446, 300 520, 300 630" stroke="#5a2c12" stroke-width="54" fill="none" stroke-linecap="round" opacity="0.7"/>)
    6.times do |i|
      y = 500 + i * 34
      s << %(<path d="M#{360 + i * 18} #{y} q 18 10 36 0" stroke="#1a0c05" stroke-width="4" fill="none" opacity="0.5"/>)
    end
    s << person(500, 650, 34, "#1a0c05")
    s << person(530, 660, 30, "#1a0c05")
    s
  end

  def scene_robot(p, rng)
    s = +""
    12.times do |i|
      y = 80 + i * 55
      s << %(<line x1="0" y1="#{y}" x2="600" y2="#{y}" stroke="#{p[:accent]}" stroke-width="1" opacity="0.08"/>)
    end
    10.times do |i|
      x = 60 + i * 55
      s << %(<line x1="#{x}" y1="0" x2="#{x}" y2="800" stroke="#{p[:accent]}" stroke-width="1" opacity="0.08"/>)
    end
    s << %(<rect x="170" y="220" width="260" height="300" rx="48" fill="#1b2a2e"/>)
    s << %(<rect x="170" y="220" width="260" height="300" rx="48" fill="none" stroke="#{p[:gold]}" stroke-width="5" opacity="0.8"/>)
    s << %(<rect x="140" y="330" width="30" height="90" rx="10" fill="#1b2a2e"/>)
    s << %(<rect x="430" y="330" width="30" height="90" rx="10" fill="#1b2a2e"/>)
    s << %(<line x1="300" y1="220" x2="300" y2="160" stroke="#{p[:gold]}" stroke-width="6"/>)
    s << %(<circle cx="300" cy="150" r="12" fill="#{p[:accent]}"/>)
    s << %(<circle cx="245" cy="320" r="34" fill="#{p[:accent]}"/>)
    s << %(<circle cx="355" cy="320" r="34" fill="#{p[:accent]}"/>)
    s << %(<circle cx="245" cy="320" r="14" fill="#08100f"/>)
    s << %(<circle cx="355" cy="320" r="14" fill="#08100f"/>)
    s << %(<rect x="240" y="400" width="120" height="26" rx="10" fill="#0d1719"/>)
    5.times do |i|
      s << %(<line x1="#{252 + i * 24}" y1="406" x2="#{252 + i * 24}" y2="420" stroke="#{p[:gold]}" stroke-width="3" opacity="0.6"/>)
    end
    s << %(<path d="M120 600 H240 V540 H360 V600 H480" stroke="#{p[:accent]}" stroke-width="3" fill="none" opacity="0.5"/>)
    s << %(<circle cx="120" cy="600" r="6" fill="#{p[:accent]}"/>)
    s << %(<circle cx="480" cy="600" r="6" fill="#{p[:accent]}"/>)
    s << %(<circle cx="300" cy="540" r="6" fill="#{p[:accent]}"/>)
    s
  end

  def scene_space(p, rng)
    s = +""
    s << %(<ellipse cx="180" cy="240" rx="180" ry="110" fill="#6b3fa0" opacity="0.35" filter="url(#soft)"/>)
    s << %(<ellipse cx="430" cy="330" rx="160" ry="90" fill="#2f6b8f" opacity="0.35" filter="url(#soft)"/>)
    s << stars(rng, 140, max_y: 700, color: p[:star])
    s << %(<circle cx="390" cy="360" r="92" fill="#c98a4a"/>)
    s << %(<circle cx="390" cy="360" r="92" fill="url(#glow)" opacity="0.35"/>)
    s << %(<ellipse cx="390" cy="360" rx="150" ry="38" fill="none" stroke="#e8c98a" stroke-width="8" opacity="0.65" transform="rotate(-18 390 360)"/>)
    s << %(<circle cx="362" cy="330" r="20" fill="#a86a34" opacity="0.5"/>)
    s << %(<circle cx="420" cy="390" r="14" fill="#a86a34" opacity="0.5"/>)
    s << %(<line x1="80" y1="560" x2="190" y2="470" stroke="#ffffff" stroke-width="3" opacity="0.6"/>)
    s << %(<circle cx="190" cy="470" r="7" fill="#ffffff"/>)
    s
  end

  def scene_train(p, rng)
    s = +""
    s << moon(470, 140, 44, "#f3e6c4", p[:glow])
    s << stars(rng, 60, max_y: 380, color: p[:star])
    s << snow(rng, 50)
    s << %(<path d="M0 660 C 150 630, 300 650, 600 620 L600 800 L0 800 Z" fill="#e8e2d8" opacity="0.15"/>)
    s << %(<path d="M0 760 L600 700" stroke="#8a7a5a" stroke-width="8" opacity="0.7"/>)
    s << %(<path d="M0 800 L600 740" stroke="#8a7a5a" stroke-width="8" opacity="0.7"/>)
    10.times do |i|
      x = i * 60
      s << %(<line x1="#{x}" y1="#{760 - i * 6}" x2="#{x + 10}" y2="#{800 - i * 6}" stroke="#5a4a2b" stroke-width="5" opacity="0.6"/>)
    end
    s << %(<rect x="120" y="480" width="360" height="150" rx="18" fill="#1b1530"/>)
    s << %(<rect x="120" y="480" width="360" height="150" rx="18" fill="none" stroke="#e8b45a" stroke-width="4" opacity="0.7"/>)
    [150, 220, 290, 360].each do |x|
      s << %(<rect x="#{x}" y="510" width="50" height="40" rx="4" fill="#f5d98a" opacity="0.85"/>)
    end
    s << %(<rect x="470" y="520" width="80" height="110" rx="10" fill="#1b1530"/>)
    s << %(<rect x="490" y="470" width="24" height="50" fill="#1b1530"/>)
    s << %(<ellipse cx="502" cy="455" rx="26" ry="14" fill="#c9c2b4" opacity="0.25" filter="url(#soft)"/>)
    [170, 260, 350, 440, 500].each do |x|
      s << %(<circle cx="#{x}" cy="640" r="26" fill="#0d0a14"/>)
      s << %(<circle cx="#{x}" cy="640" r="10" fill="#5a4a2b"/>)
    end
    s << %(<path d="M120 480 q 180 -20 360 0" stroke="#ffffff" stroke-width="5" fill="none" opacity="0.5"/>)
    s
  end

  def scene_island(p, rng)
    s = +""
    s << %(<ellipse cx="200" cy="150" rx="180" ry="70" fill="#2a3a3a" opacity="0.6" filter="url(#soft)"/>)
    s << %(<ellipse cx="450" cy="190" rx="160" ry="60" fill="#2a3a3a" opacity="0.5" filter="url(#soft)"/>)
    s << %(<polyline points="380,120 350,220 390,220 350,320" stroke="#f5d98a" stroke-width="5" fill="none" opacity="0.8"/>)
    s << %(<path d="M0 600 C 100 580, 200 620, 300 600 C 400 580, 500 620, 600 600 L600 800 L0 800 Z" fill="#0d2a2e"/>)
    s << %(<path d="M0 650 C 120 630, 240 670, 360 650 C 480 630, 540 660, 600 650" stroke="#3a6b6b" stroke-width="3" fill="none" opacity="0.4"/>)
    s << %(<path d="M0 700 C 120 680, 240 720, 360 700 C 480 680, 540 710, 600 700" stroke="#3a6b6b" stroke-width="3" fill="none" opacity="0.3"/>)
    s << %(<path d="M180 620 L240 480 L360 460 L430 540 L470 620 Z" fill="#1b1f1f"/>)
    s << %(<rect x="270" y="400" width="100" height="110" fill="#141818"/>)
    s << %(<polygon points="260,400 320,340 380,400" fill="#141818"/>)
    s << %(<rect x="310" y="360" width="20" height="40" fill="#141818"/>)
    s << %(<polygon points="310,360 320,330 330,360" fill="#141818"/>)
    [[285, 430], [320, 430], [355, 430], [285, 470], [355, 470]].each do |x, y|
      s << %(<rect x="#{x}" y="#{y}" width="14" height="18" fill="#f5d98a" opacity="0.8"/>)
    end
    40.times do
      x = rng.rand(0..600)
      y = rng.rand(0..500)
      s << %(<line x1="#{x}" y1="#{y}" x2="#{x - 6}" y2="#{y + 22}" stroke="#bfe9ff" stroke-width="1.5" opacity="#{rng.rand(0.1..0.3).round(2)}"/>)
    end
    s
  end

  def scene_detective(p, rng)
    s = +""
    s << %(<rect width="600" height="800" fill="url(#glow)" opacity="0.18"/>)
    s << city_skyline(rng, 620, "#1b1f1a", "#f5c451", max_h: 170)
    s << %(<rect x="470" y="360" width="46" height="260" fill="#1b1f1a"/>)
    s << %(<polygon points="470,360 493,300 516,360" fill="#1b1f1a"/>)
    s << %(<circle cx="493" cy="390" r="14" fill="#f5c451" opacity="0.8"/>)
    s << %(<ellipse cx="300" cy="560" rx="320" ry="40" fill="#c9c2b4" opacity="0.12" filter="url(#soft)"/>)
    s << %(<ellipse cx="300" cy="640" rx="340" ry="36" fill="#c9c2b4" opacity="0.1" filter="url(#soft)"/>)
    s << %(<circle cx="130" cy="500" r="60" fill="url(#glow)" opacity="0.9"/>)
    s << %(<rect x="126" y="520" width="8" height="150" fill="#1b1f1a"/>)
    s << %(<rect x="116" y="480" width="28" height="34" rx="5" fill="#f5d98a" opacity="0.9"/>)
    s << person(300, 620, 100, "#0d130b")
    s << %(<ellipse cx="300" cy="610" rx="26" ry="8" fill="#0d130b"/>)
    s << %(<path d="M274 610 q 26 -40 52 0" fill="#0d130b"/>)
    s << %(<circle cx="390" cy="600" r="42" fill="none" stroke="#e8b45a" stroke-width="7" opacity="0.8"/>)
    s << %(<line x1="420" y1="630" x2="460" y2="670" stroke="#e8b45a" stroke-width="10" stroke-linecap="round" opacity="0.8"/>)
    s
  end

  def scene_time(p, rng)
    s = +""
    s << stars(rng, 110, max_y: 700, color: p[:star])
    9.times do |i|
      y = 300 + i * 46
      s << %(<path d="M0 #{y} Q 300 #{y - 60} 600 #{y}" stroke="#{p[:accent]}" stroke-width="1.5" fill="none" opacity="0.18"/>)
    end
    s << %(<circle cx="300" cy="360" r="150" fill="url(#glow)" opacity="0.8"/>)
    s << %(<circle cx="300" cy="360" r="96" fill="#05060a"/>)
    s << %(<ellipse cx="300" cy="360" rx="170" ry="34" fill="none" stroke="#e8b45a" stroke-width="10" opacity="0.75" transform="rotate(-12 300 360)"/>)
    s << %(<ellipse cx="300" cy="360" rx="140" ry="22" fill="none" stroke="#fff0c0" stroke-width="3" opacity="0.6" transform="rotate(-12 300 360)"/>)
    s << %(<circle cx="300" cy="620" r="86" fill="none" stroke="#e8b45a" stroke-width="4" opacity="0.5"/>)
    12.times do |i|
      a = i * Math::PI / 6
      x1 = (300 + Math.cos(a) * 70).round(1)
      y1 = (620 + Math.sin(a) * 70).round(1)
      x2 = (300 + Math.cos(a) * 80).round(1)
      y2 = (620 + Math.sin(a) * 80).round(1)
      s << %(<line x1="#{x1}" y1="#{y1}" x2="#{x2}" y2="#{y2}" stroke="#e8b45a" stroke-width="3" opacity="0.5"/>)
    end
    s << %(<line x1="300" y1="620" x2="300" y2="560" stroke="#e8b45a" stroke-width="4" opacity="0.8"/>)
    s << %(<line x1="300" y1="620" x2="348" y2="646" stroke="#e8b45a" stroke-width="4" opacity="0.8"/>)
    s
  end

  def scene_code(p, rng)
    s = +""
    y = 90
    while y < 760
      w = rng.rand(60..300)
      x = rng.rand(50..180)
      color = [p[:accent], p[:gold], "#ffffff"].sample(random: rng)
      op = rng.rand(0.08..0.32).round(2)
      s << %(<rect x="#{x}" y="#{y}" width="#{w}" height="7" rx="3.5" fill="#{color}" opacity="#{op}"/>)
      y += 26
    end
    s << %(<circle cx="390" cy="420" r="160" fill="url(#glow)" opacity="0.5"/>)
    s << %(<polygon points="390,260 500,380 440,540 340,540 280,380" fill="#dff3ff" opacity="0.16"/>)
    s << %(<polygon points="390,260 500,380 390,420" fill="#ffffff" opacity="0.25"/>)
    s << %(<polygon points="390,260 280,380 390,420" fill="#9fd8ff" opacity="0.18"/>)
    s << %(<polygon points="390,420 500,380 440,540" fill="#6bb8e8" opacity="0.22"/>)
    s << %(<polygon points="390,420 280,380 340,540" fill="#4f9fd8" opacity="0.18"/>)
    s << %(<polygon points="390,260 500,380 440,540 340,540 280,380" fill="none" stroke="#bfe9ff" stroke-width="2" opacity="0.7"/>)
    s
  end
end
