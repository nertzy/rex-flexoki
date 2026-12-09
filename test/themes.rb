require "json"

def luminance(rgb)
  raise "Invalid sRGB color: #{rgb.inspect}" unless /\A#[0-9a-f]{6}\z/i.match?(rgb)
  channels = rgb.delete_prefix("#").scan(/../).map do |hex|
    n = hex.hex / 255.0
    n <= 0.04045 ? n / 12.92 : ((n + 0.055) / 1.055)**2.4
  end
  channels.zip([0.2126, 0.7152, 0.0722]).sum { |value, weight| value * weight }
end

def contrast(a, b)
  dark, light = [luminance(a), luminance(b)].sort
  (light + 0.05) / (dark + 0.05)
end

glow = JSON.parse(File.read("glow/rex-flexoki.json"))
%w[document text paragraph].each do |role|
  raise "Glow #{role}: expected terminal foreground" if glow.fetch(role, {}).key?("color")
end

%w[light dark].each do |mode|
  name = "rex-flexoki-#{mode}"
  terminal = File.readlines("rex/#{name}", chomp: true).map { |line| line.split(" = ", 2) }
  palette, settings = terminal.partition { |key, _| key == "palette" }
  slots = palette.map { |_, value| value.split("=", 2) }
  raise "#{name}: expected ANSI slots 0-15" unless slots.map(&:first).sort == (0..15).map(&:to_s).sort
  slots.each { |_, rgb| luminance(rgb) }
  settings = settings.to_h
  pi = JSON.parse(File.read("pi/#{name}.json"))
  raise "#{name}: wrong identity" unless pi.fetch("name") == name && pi.fetch("appearance") == mode
  vars = pi.fetch("vars")
  colors = pi.fetch("colors").transform_values { |v| v.start_with?("#") ? v : vars.fetch(v) }
  (colors.values + settings.values).each { |rgb| luminance(rgb) }
  canvas = settings.fetch("background")
  raise "#{name}: palettes disagree" unless canvas == vars.fetch("canvas") && settings.fetch("foreground") == colors.fetch("text")
  prompt = colors.fetch("userMessageBg")
  check = lambda do |role, foreground, background, floor|
    ratio = contrast(foreground, background)
    raise "%s: %s (%s on %s) %.2f:1, need %s:1" % [name, role, foreground, background, ratio, floor] if ratio < floor
  end

  check.call("default terminal text", settings.fetch("foreground"), canvas, 4.5)
  glow.each do |role, style|
    raise "Glow #{role}: expected terminal background" if style.key?("background_color")
    check.call("Glow #{role}", slots.to_h.fetch(style.fetch("color")), canvas, 4.5) if style.key?("color")
  end

  highlighted = JSON.parse(File.read("glow/#{name}.json"))
  chroma = highlighted.fetch("code_block").delete("chroma") { raise "#{name}: missing Glow syntax colors" }
  raise "#{name}: only fenced syntax should differ from the terminal style" unless highlighted == glow
  syntax_roles = {
    "text" => "mdCodeBlock", "comment" => "syntaxComment", "keyword" => "syntaxKeyword",
    "keyword_type" => "syntaxType", "operator" => "syntaxOperator", "punctuation" => "syntaxPunctuation",
    "name" => "syntaxVariable", "name_builtin" => "syntaxFunction", "name_function" => "syntaxFunction",
    "name_tag" => "syntaxType", "name_attribute" => "syntaxType", "name_class" => "syntaxType",
    "name_constant" => "syntaxType", "literal_string" => "syntaxString", "literal_number" => "syntaxNumber"
  }
  expected = syntax_roles.transform_values { |pi_role| { "color" => colors.fetch(pi_role) } }
  raise "#{name}: Glow syntax must match the pi roles" unless chroma == expected
  chroma.each { |token, style| check.call("Glow #{token}", style.fetch("color"), canvas, 4.5) }

  if mode == "light"
    raise "#{name}: expected a faint paper tint" unless (1.15..1.35).cover?(contrast(prompt, canvas))
  else
    check.call("user band", prompt, canvas, 2)
  end
  check.call("user text", colors.fetch("userMessageText"), prompt, 7)
  pending = colors.fetch("toolPendingBg")
  tool_fills = colors.values_at("toolPendingBg", "toolSuccessBg", "toolErrorBg")
  tool_fills.combination(2) do |a, b|
    raise "#{name}: tool fills must have distinct colors" if a == b
    raise "#{name}: #{a} and #{b} differ in brightness (need at most 1.05:1)" if contrast(a, b) > 1.05
  end
  tool_fills.each do |fill|
    raise "#{name}: expected a faint tool tint for #{fill}" unless (1.1..1.35).cover?(contrast(fill, canvas))
  end
  # The selector already has a cursor; its fill only reinforces that cue.
  row_tint = contrast(colors.fetch("selectedBg"), canvas)
  raise "#{name}: expected a faint pi selection tint" unless (1.1..1.4).cover?(row_tint)
  check.call("search match", colors.fetch("searchMatchBg"), canvas, 3)
  check.call("search text", colors.fetch("searchMatchText"), colors.fetch("searchMatchBg"), 4.5)

  # These text roles can travel with Markdown, tool output, or selected history rows.
  surfaces = %w[userMessageBg customMessageBg selectedBg toolPendingBg toolSuccessBg toolErrorBg]
  foregrounds = %w[text muted dim accent warning error success toolTitle toolOutput customMessageLabel
                   mdLink mdLinkUrl mdCode mdCodeBlock mdCodeBlockBorder mdHeading mdQuote mdListBullet toolDiffAdded toolDiffRemoved toolDiffContext]
  foregrounds += colors.keys.grep(/\Asyntax/)
  foregrounds.each do |fg|
    surfaces.each { |bg| check.call("#{fg}/#{bg}", colors.fetch(fg), colors.fetch(bg), 4.5) }
  end
  check.call("selected range", settings.fetch("selection-background"), canvas, 3)
  check.call("selected text", settings.fetch("selection-foreground"), settings.fetch("selection-background"), 4.5)
  check.call("cursor", settings.fetch("cursor-color"), canvas, 3)
  check.call("cursor text", settings.fetch("cursor-text"), settings.fetch("cursor-color"), 4.5)
  # Black and white slots double as background colors. Check the chromatic ANSI pairs.
  (1..6).each do |i|
    normal, bright = [i, i + 8].map { |slot| slots.to_h.fetch(slot.to_s) }
    raise "#{name}: ANSI #{i} and #{i + 8} are identical" if normal == bright
    [normal, bright].each { |rgb| check.call("ANSI #{i}/#{i + 8}", rgb, canvas, 4.5) }
  end
  puts "%s: running/canvas %.2f:1, running/finished %.2f:1, user text/band %.2f:1" %
    [name, contrast(pending, canvas), contrast(pending, colors.fetch("toolSuccessBg")), contrast(colors.fetch("userMessageText"), prompt)]
end
