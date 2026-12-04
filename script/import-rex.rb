require "json"
require "open3"

client = ENV["REX_CLIENT"]
if client.to_s.empty?
  output, status = Open3.capture2("rex", "client", "ls", "--json")
  abort "Could not list Rex clients." unless status.success?
  apps = JSON.parse(output).fetch("clients").select do |entry|
    entry.dig("info", "kind") == "app" && entry.dig("info", "platform") == "macos"
  end
  abort "Open Rex on this Mac, then retry." if apps.empty?
  abort "Choose the local Mac app from rex client ls and set REX_CLIENT to its ID." unless apps.one?
  client = apps.first.fetch("client_id")
end

%w[light dark].each do |appearance|
  file = File.expand_path("../rex/rex-flexoki-#{appearance}", __dir__)
  system("rex", "-C", client, "do", "client.theme.import", "path=#{file}", exception: true)
end
