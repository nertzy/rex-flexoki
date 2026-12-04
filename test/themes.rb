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
  colors = pi.fetch("colors").transform_values { |v| vars.fetch(v) }
  (colors.values + settings.values).each { |rgb| luminance(rgb) }
  canvas = settings.fetch("background")
  raise "#{name}: palettes disagree" unless canvas == vars.fetch("canvas") && settings.fetch("foreground") == colors.fetch("text")
  prompt = colors.fetch("userMessageBg")
  pairs = [
    [colors.fetch("userMessageText"), prompt, 7],
    [colors.fetch("dim"), canvas, 4.5],
    [colors.fetch("toolOutput"), colors.fetch("toolErrorBg"), 4.5],
    [settings.fetch("selection-foreground"), settings.fetch("selection-background"), 4.5],
    [canvas, prompt, 1.5]
  ]
  pairs.each do |a, b, floor|
    raise "#{name}: #{a} on #{b} below #{floor}:1" if contrast(a, b) < floor
  end
  puts "%s: prompt/canvas %.2f:1, text/prompt %.2f:1" % [name, contrast(prompt, canvas), contrast(colors.fetch("userMessageText"), prompt)]
end
