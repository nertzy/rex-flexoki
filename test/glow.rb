require "open3"

sample = <<~'MD'
  # Heading

  Ordinary prose.

  A [link](https://example.org) and `inline code`.

  ```ruby
  def greet = "hello"
  ```

  ```sh
  printf '%s\n' "ready"
  ```

  ```json
  { "retries": 3 }
  ```
MD

# Capture the renderer directly, regardless of the user's interactive Glow settings.
env = { "TERM" => "xterm-256color", "CLICOLOR_FORCE" => "1", "NO_COLOR" => nil,
        "GLOW_PAGER" => "false", "GLOW_TUI" => "false" }
%w[rex-flexoki rex-flexoki-light rex-flexoki-dark].each do |name|
  output, error, status = Open3.capture3(env, "glow", "-s", "./glow/#{name}.json", "-w", "60", "-", stdin_data: sample)
  abort "#{name}: Glow render failed: #{error}" unless status.success?
  raise "#{name}: expected plain body text" unless output.lines.any? { |line| line.strip == "Ordinary prose." }
  raise "#{name}: expected a styled link" unless output.include?("https://example.org") && output.match?(/\e\[[;\d]*mlink\e\[/)
  raise "#{name}: expected styled inline code" unless output.match?(/\e\[[;\d]+minline code\e\[/)
  plain = output.gsub(/\e\[[;\d]*m/, "")
  raise "#{name}: missing Ruby code" unless plain.include?('def greet = "hello"')
  raise "#{name}: missing shell code" unless plain.include?(%q(printf '%s\n' "ready"))
  raise "#{name}: missing JSON code" unless plain.include?('{ "retries": 3 }')

  unless name == "rex-flexoki"
    [["def", '"hello"'], ["printf", %q('%s\n')], ['"retries"', "3"]].each do |tokens|
      styles = tokens.map { |token| output[/\e\[(38;[;\d]+)m#{Regexp.escape(token)}\e\[/, 1] }
      raise "#{name}: expected distinct foregrounds for #{tokens.join(' and ')}" if styles.include?(nil) || styles.uniq.size < 2
    end
  end
  puts "#{name}: Glow rendered prose, link, inline code and language fences"
end
