# frozen_string_literal: true

# Run by build.sh. Only local targets are checked so builds can run offline.
require "json"
require "nokogiri"
require "set"
require "uri"
require "yaml"

root, origin, base = ARGV
site = URI(origin)
prefix = "#{base.delete_suffix("/")}/"
documents = {}
targets = []
errors = []

Dir.glob("**/*.html", base: root).sort.each do |path|
  doc = Nokogiri::HTML5(File.read(File.join(root, path)))
  documents[path] = doc
  ids = doc.css("[id]").map { |node| node["id"] }
  errors << "#{path} contains duplicate IDs" unless ids.uniq == ids
  errors << "#{path} has an image without alt text" if doc.at_css("img:not([alt])")
  doc.css("a[href], link[href], img[src], script[src], source[src], meta[property='og:image']").each do |node|
    targets << [path, node["href"] || node["src"] || node["content"]]
  end
end

# Only the icon selectors used on this site ship with the stylesheets.
icon_rules = Set.new
Dir.glob("**/*.css", base: root).each do |path|
  css = File.read(File.join(root, path))
  css.scan(/url\(\s*['"]?([^)'"]+)/i) { |url| targets << [path, url.first.strip] }
  css.scan(/\.((?:fa|ai)-[\w-]+)::?before\b/) { |match| icon_rules << match.first }
end
documents.each do |path, doc|
  doc.css("i.fa, i.fas, i.fab, i.ai").each do |icon|
    next if icon.classes.any? { |name| icon_rules.include?(name) }

    errors << "#{path} has no CSS glyph for #{icon['class']}"
  end
end

manifest = "images/manifest.json"
JSON.parse(File.read(File.join(root, manifest))).fetch("icons").each do |icon|
  targets << [manifest, icon.fetch("src")]
end
sitemap = Nokogiri::XML(File.read(File.join(root, "sitemap.xml"))) { |xml| xml.strict }
sitemap.remove_namespaces!.xpath("//loc").each { |loc| targets << ["sitemap.xml", loc.text] }
feed = Nokogiri::XML(File.read(File.join(root, "feed.xml"))) { |xml| xml.strict }
feed.xpath("//link").each { |link| targets << ["feed.xml", link.text] }

checked = 0
referenced = Set.new
targets.each do |source, raw|
  if raw.to_s.strip.empty?
    errors << "#{source} has an empty link or resource path"
    next
  end
  next if raw.match?(/\A(?:mailto|tel|data):/i)
  errors << "#{source} uses a fragile relative image path #{raw}" if source.end_with?(".html") && raw.start_with?("../images/")

  url = URI.join("#{site.origin}#{prefix}#{source.delete_suffix('index.html')}", raw)
  next unless url.hostname == site.hostname

  checked += 1
  unless url.path.start_with?(prefix)
    errors << "#{source} links outside #{prefix} via #{raw}"
    next
  end
  path = URI::DEFAULT_PARSER.unescape(url.path.delete_prefix(prefix))
  path += "index.html" if path.empty? || path.end_with?("/")
  path += ".html" if documents.key?("#{path}.html")
  referenced << path
  if path.split("/").include?("..") || !File.file?(File.join(root, path))
    errors << "#{source} references a missing file at #{raw}"
  elsif documents[path] && !url.fragment.to_s.empty?
    id = URI::DEFAULT_PARSER.unescape(url.fragment)
    errors << "#{source} links to a missing anchor at #{raw}" unless documents[path].at_xpath("//*[@id=$id]", nil, id: id)
  end
rescue URI::Error => e
  errors << "#{source} contains an invalid URL #{raw} (#{e.message})"
end

# Some files may be linked from outside the site, so report them without failing the build.
Dir.glob("{images,assets/fonts,assets/webfonts}/**/*", base: root).each do |path|
  next if referenced.include?(path) || !File.file?(File.join(root, path))

  warn "No local reference found for #{path}"
end

# The rendered bibliography must preserve each paper's year, venue, category and status.
records = JSON.parse(File.read("_pages/papers.json"))
expected = Hash.new { |hash, year| hash[year] = [] }
badges = ["Best Paper Award", "Best Student Paper Award", "Best Paper Award Nomination", "Invited Paper"]
{"会议录用记录" => "Conference", "会议论文" => "Conference", "期刊论文" => "Journal"}.each do |key, type|
  records.fetch(key, []).each do |paper|
    abbr = paper[type == "Conference" ? "会议简称" : "期刊简称"].to_s.strip
    labels = [abbr, type].reject(&:empty?)
    labels << "Accepted" if key == "会议录用记录"
    labels << "Early Access" if paper["出版状态"] == "Early Access"
    labels << paper["备注"] if badges.include?(paper["备注"])
    expected[paper.fetch("年度")] << labels
  end
end
pubs = documents.fetch("publications/index.html")
years = pubs.css(".publication-year h2").map(&:text)
errors << "Publication years are missing or out of order" unless years == expected.keys.sort.reverse
pubs.css(".publication-list").each_with_index do |list, i|
  labels = list.css("li").map { |item| item.css(".paper-abbr, .paper-type > span, .paper-status, .tag").map(&:text) }
  errors << "Check publication labels or counts in #{years[i]}" unless labels == expected[years[i]]
end
errors << "Missing publication list" unless pubs.css(".publication-list").size == years.size

projects = YAML.safe_load_file("_data/projects.yml")
areas = YAML.safe_load_file("_data/research.yml").map { |area| area.fetch("id") }
news = YAML.safe_load_file("_data/news.yml")
software = YAML.safe_load_file("_data/code_projects.yml")
unknown = projects.map { |project| project.fetch("area") } - areas
errors << "Unknown research areas #{unknown.join(', ')}" unless unknown.empty?
ids = YAML.safe_load_file("_pages/about.md").fetch("selected_papers")
ids += projects.flat_map { |project| project.fetch("papers", []) }
ids += (news + software).filter_map { |entry| entry["paper"] }
index = JSON.parse(File.read("_data/paper_links.json"))
missing = ids.uniq - index.keys
errors << "Unknown paper IDs #{missing.join(', ')}" unless missing.empty?
unless news.size == feed.xpath("//item").size && news.size == documents.fetch("news/index.html").css(".news-list li").size
  errors << "News archive and RSS counts must match _data/news.yml"
end

abort errors.uniq.join("\n") unless errors.empty?
puts "Checked #{documents.size} HTML files, #{checked} local references, #{expected.values.sum(&:size)} papers and #{news.size} news items."
