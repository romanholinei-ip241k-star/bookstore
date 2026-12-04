# Спільні примітиви для генератора SVG-обкладинок.
module Covers
  W = 600
  H = 800

  module_function

  def stars(rng, count, max_y: 430, color: "#ffffff", min_op: 0.3, max_op: 0.95)
    (1..count).map do
      x = rng.rand(8.0..(W - 8.0)).round(1)
      y = rng.rand(8.0..max_y.to_f).round(1)
      rad = rng.rand(0.6..1.9).round(2)
      op = rng.rand(min_op..max_op).round(2)
      %(<circle cx="#{x}" cy="#{y}" r="#{rad}" fill="#{color}" opacity="#{op}"/>)
    end.join
  end

  def snow(rng, count)
    (1..count).map do
      x = rng.rand(0.0..W.to_f).round(1)
      y = rng.rand(0.0..H.to_f).round(1)
      rad = rng.rand(0.8..2.2).round(2)
      %(<circle cx="#{x}" cy="#{y}" r="#{rad}" fill="#fff" opacity="#{rng.rand(0.2..0.75).round(2)}"/>)
    end.join
  end

  def sparkle(cx, cy, s, color, op: 0.85)
    %(<path d="M#{cx} #{cy - s} L#{cx + s * 0.22} #{cy - s * 0.22} L#{cx + s} #{cy} L#{cx + s * 0.22} #{cy + s * 0.22} L#{cx} #{cy + s} L#{cx - s * 0.22} #{cy + s * 0.22} L#{cx - s} #{cy} L#{cx - s * 0.22} #{cy - s * 0.22} Z" fill="#{color}" opacity="#{op}"/>)
  end

  def diamond(cx, cy, s, color, op: 0.8)
    %(<path d="M#{cx} #{cy - s} L#{cx + s} #{cy} L#{cx} #{cy + s} L#{cx - s} #{cy} Z" fill="#{color}" opacity="#{op}"/>)
  end

  def common_defs(p)
    <<~SVG
      <linearGradient id="bg" x1="0" y1="0" x2="0.65" y2="1">
        <stop offset="0" stop-color="#{p[:bg1]}"/>
        <stop offset="1" stop-color="#{p[:bg2]}"/>
      </linearGradient>
      <radialGradient id="vignette" cx="50%" cy="42%" r="78%">
        <stop offset="52%" stop-color="#000" stop-opacity="0"/>
        <stop offset="100%" stop-color="#000" stop-opacity="0.55"/>
      </radialGradient>
      <linearGradient id="bottomFade" x1="0" y1="0" x2="0" y2="1">
        <stop offset="0" stop-color="#000" stop-opacity="0"/>
        <stop offset="1" stop-color="#000" stop-opacity="0.78"/>
      </linearGradient>
      <linearGradient id="spine" x1="0" y1="0" x2="1" y2="0">
        <stop offset="0" stop-color="#000" stop-opacity="0.6"/>
        <stop offset="1" stop-color="#000" stop-opacity="0"/>
      </linearGradient>
      <radialGradient id="glow" cx="50%" cy="50%" r="50%">
        <stop offset="0" stop-color="#{p[:glow]}" stop-opacity="0.9"/>
        <stop offset="1" stop-color="#{p[:glow]}" stop-opacity="0"/>
      </radialGradient>
      <filter id="soft"><feGaussianBlur stdDeviation="18"/></filter>
      <filter id="grain">
        <feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="2" stitchTiles="stitch"/>
        <feColorMatrix type="saturate" values="0"/>
      </filter>
    SVG
  end

  def frame(p)
    <<~SVG
      <rect x="24" y="24" width="552" height="752" fill="none" stroke="#{p[:gold]}" stroke-opacity="0.5" stroke-width="2"/>
      <rect x="32" y="32" width="536" height="736" fill="none" stroke="#{p[:gold]}" stroke-opacity="0.2" stroke-width="1"/>
      <rect width="26" height="800" fill="url(#spine)"/>
      <line x1="26" y1="0" x2="26" y2="800" stroke="#{p[:gold]}" stroke-opacity="0.4" stroke-width="1.5"/>
      #{diamond(300, 44, 5, p[:gold], op: 0.7)}
      #{diamond(300, 756, 5, p[:gold], op: 0.7)}
    SVG
  end

  def cover_svg(p, body)
    <<~SVG
      <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 600 800" width="600" height="800" preserveAspectRatio="xMidYMid slice" role="img">
        <defs>#{common_defs(p)}</defs>
        <rect width="600" height="800" fill="url(#bg)"/>
        #{body}
        <rect y="520" width="600" height="280" fill="url(#bottomFade)"/>
        <rect width="600" height="800" fill="url(#vignette)"/>
        <rect width="600" height="800" filter="url(#grain)" opacity="0.05" style="mix-blend-mode:overlay"/>
        #{frame(p)}
      </svg>
    SVG
  end

  def city_skyline(rng, base_y, color, window_color, max_h: 180, min_h: 50)
    s = +""
    x = -20
    while x < W
      w = rng.rand(26..72)
      h = rng.rand(min_h..max_h)
      y = base_y - h
      s << %(<rect x="#{x}" y="#{y}" width="#{w}" height="#{H - y}" fill="#{color}"/>)
      cols = (w / 15).floor
      rows = (h / 22).floor
      rows.times do |row|
        cols.times do |col|
          next if rng.rand > 0.38
          wx = x + 6 + col * 15
          wy = y + 9 + row * 22
          s << %(<rect x="#{wx}" y="#{wy}" width="4" height="7" fill="#{window_color}" opacity="#{rng.rand(0.25..0.9).round(2)}"/>)
        end
      end
      x += w + rng.rand(5..16)
    end
    s
  end

  def person(cx, top, h, color, op: 1)
    hr = h * 0.11
    hc = top + hr
    neck = top + hr * 2
    hip = top + h * 0.6
    s = +""
    s << %(<circle cx="#{cx}" cy="#{hc.round(1)}" r="#{hr.round(1)}" fill="#{color}" opacity="#{op}"/>)
    s << %(<line x1="#{cx}" y1="#{neck.round(1)}" x2="#{cx}" y2="#{hip.round(1)}" stroke="#{color}" stroke-width="#{(h * 0.16).round(1)}" stroke-linecap="round" opacity="#{op}"/>)
    s << %(<line x1="#{cx}" y1="#{(top + h * 0.32).round(1)}" x2="#{(cx - h * 0.17).round(1)}" y2="#{(top + h * 0.5).round(1)}" stroke="#{color}" stroke-width="#{(h * 0.07).round(1)}" stroke-linecap="round" opacity="#{op}"/>)
    s << %(<line x1="#{cx}" y1="#{(top + h * 0.32).round(1)}" x2="#{(cx + h * 0.17).round(1)}" y2="#{(top + h * 0.5).round(1)}" stroke="#{color}" stroke-width="#{(h * 0.07).round(1)}" stroke-linecap="round" opacity="#{op}"/>)
    s << %(<line x1="#{cx}" y1="#{hip.round(1)}" x2="#{(cx - h * 0.13).round(1)}" y2="#{(top + h).round(1)}" stroke="#{color}" stroke-width="#{(h * 0.08).round(1)}" stroke-linecap="round" opacity="#{op}"/>)
    s << %(<line x1="#{cx}" y1="#{hip.round(1)}" x2="#{(cx + h * 0.13).round(1)}" y2="#{(top + h).round(1)}" stroke="#{color}" stroke-width="#{(h * 0.08).round(1)}" stroke-linecap="round" opacity="#{op}"/>)
    s
  end

  def pine(cx, base, h, color, op: 1)
    s = +""
    3.times do |i|
      tw = h * 0.34 * (1 - i * 0.16)
      ty = base - h * (0.18 + i * 0.24)
      th = h * 0.38
      s << %(<polygon points="#{cx},#{(ty - th).round(1)} #{(cx - tw).round(1)},#{ty.round(1)} #{(cx + tw).round(1)},#{ty.round(1)}" fill="#{color}" opacity="#{op}"/>)
    end
    s << %(<rect x="#{(cx - 3).round(1)}" y="#{(base - 10).round(1)}" width="6" height="14" fill="#{color}" opacity="#{op}"/>)
    s
  end

  def moon(cx, cy, rad, color, _glow)
    %(<circle cx="#{cx}" cy="#{cy}" r="#{rad * 2.4}" fill="url(#glow)" opacity="0.9"/>) +
      %(<circle cx="#{cx}" cy="#{cy}" r="#{rad}" fill="#{color}"/>)
  end

  def gear(cx, cy, rad, color)
    s = +""
    8.times do |i|
      a = i * Math::PI / 4
      x = (cx + Math.cos(a) * rad).round(1)
      y = (cy + Math.sin(a) * rad).round(1)
      s << %(<rect x="#{(x - 10).round(1)}" y="#{(y - 10).round(1)}" width="20" height="20" fill="#{color}" opacity="0.8" transform="rotate(#{i * 45} #{x} #{y})"/>)
    end
    s << %(<circle cx="#{cx}" cy="#{cy}" r="#{rad}" fill="none" stroke="#{color}" stroke-width="16" opacity="0.8"/>)
    s << %(<circle cx="#{cx}" cy="#{cy}" r="#{(rad * 0.35).round(1)}" fill="none" stroke="#{color}" stroke-width="8" opacity="0.6"/>)
    s
  end
end
