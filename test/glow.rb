require "open3"

sample = <<~'MD'
  # Heading

  Ordinary prose.

  A [link](https://example.org) and `inline code`.

  ```ruby
  puts "fenced code"
  ```
MD
output, error, status = Open3.capture3({ "TERM" => "xterm-256color", "CLICOLOR_FORCE" => "1", "NO_COLOR" => nil },
  "glow", "-s", "./glow/rex-flexoki.json", "-w", "60", "-", stdin_data: sample)
abort "Glow render failed: #{error}" unless status.success?
raise "Expected plain body text" unless output.lines.any? { |line| line.strip == "Ordinary prose." }
raise "Expected readable fenced code" unless output.include?('puts "fenced code"')
raise "Expected a styled link" unless output.include?("https://example.org") && output.match?(/\e\[[;\d]*mlink\e\[/)
raise "Expected styled inline code" unless output.match?(/\e\[[;\d]+minline code\e\[/)
puts "rex-flexoki: Glow rendered prose, link, inline code and fenced code"
