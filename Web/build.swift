import Foundation

func read(_ path: String) throws -> String {
    try String(contentsOfFile: path, encoding: .utf8)
}

func escape(_ value: String) -> String {
    value.replacingOccurrences(of: "&", with: "&amp;")
        .replacingOccurrences(of: "<", with: "&lt;")
        .replacingOccurrences(of: ">", with: "&gt;")
}

// Lightweight highlighting for the tour's examples. Always escape source before emitting markup.
let tokens = try NSRegularExpression(pattern: ##"""
(//[^\n]*|/\*[\s\S]*?\*/)|("""[\s\S]*?"""|"(?:\\.|[^"\\])*")|(@\w+|#\w+|\b(?:actor|any|as|async|await|borrowing|case|catch|class|consuming|default|defer|do|else|enum|extension|false|for|func|guard|if|import|in|init|inout|is|let|mutating|nil|private|protocol|public|return|self|some|static|struct|switch|throw|throws|true|try|var|where|while)\b)|(\b[A-Z]\w*\b)|(\b\d+\b)|(\b\w+(?=\())
"""##)

func highlight(_ source: String) -> String {
    let text = source as NSString
    var html = ""
    var start = 0
    for hit in tokens.matches(in: source, range: NSRange(location: 0, length: text.length)) {
        html += escape(text.substring(with: NSRange(location: start, length: hit.range.location - start)))
        let group = (1..<hit.numberOfRanges).first { hit.range(at: $0).location != NSNotFound }!
        html += "<span class='t\(group)'>" + escape(text.substring(with: hit.range)) + "</span>"
        start = NSMaxRange(hit.range)
    }
    return html + escape(text.substring(from: start))
}

func notes(_ text: String) -> String {
    text.components(separatedBy: "```").enumerated().map { index, part in
        if index.isMultiple(of: 2) {
            let prose = part.trimmingCharacters(in: .newlines)
            let formatted = escape(prose).replacingOccurrences(of: "`([^`\\n]+)`", with: "<code>$1</code>", options: .regularExpression)
            return "<p>\(formatted)</p>"
        }
        let lines = part.components(separatedBy: "\n")
        let code = lines.dropFirst().joined(separator: "\n").trimmingCharacters(in: .newlines)
        return "<pre>" + (lines.first == "swift" ? highlight(code) : escape(code)) + "</pre>"
    }.joined()
}

let files = FileManager.default
let pages = try files.contentsOfDirectory(atPath: "Presentation").filter { $0.first?.isNumber == true }.sorted()
precondition(pages.count == 40, "Expected 40 Swift examples")
let repository = "https://github.com/jollyjinx/2026-09.Swift-Introduction"
var links = ""
var slides = ""
for (offset, folder) in pages.enumerated() {
    let number = String(format: "%03d", offset + 1)
    let path = "Presentation/\(folder)/main.swift"
    let source = try read(path)
    let prefix = "/*\n# \(offset + 1) — "
    precondition(folder.hasPrefix(number + "-") && source.hasPrefix(prefix), "Unexpected page heading in \(path)")
    let parts = String(source.dropFirst(prefix.count)).components(separatedBy: "*/")
    let header = parts[0].components(separatedBy: "\n")
    let title = escape(header[0])
    let explanation = notes(header.dropFirst().joined(separator: "\n"))
    let code = parts.dropFirst().joined(separator: "*/").trimmingCharacters(in: .newlines)
    precondition(!code.isEmpty, "Missing code in \(path)")
    let lines = (1...code.components(separatedBy: "\n").count).map(String.init).joined(separator: "\n")
    links += "<a href='#\(number)'><small>\(number)</small> \(title)</a>\n"
    slides += """
    <article \(offset == 0 ? "" : "hidden")>
      <h1>\(title)</h1>
      \(explanation)
      <section>
        <div class="bar"><strong>main.swift</strong><a href="\(repository)/blob/main/\(path)" target="_blank" rel="noopener">View on GitHub ↗</a></div>
        <pre tabindex="0"><span class="lines" aria-hidden="true">\(lines)</span><code>\(highlight(code))</code></pre>
        <div class="command"><code>swift run \(folder)</code></div>
      </section>
    </article>
    """
}

let html = try read("Web/template.html")
    .replacingOccurrences(of: "{{style}}", with: read("Web/style.css"))
    .replacingOccurrences(of: "{{script}}", with: read("Web/navigation.js"))
    .replacingOccurrences(of: "{{links}}", with: links)
    .replacingOccurrences(of: "{{slides}}", with: slides)
try files.createDirectory(atPath: ".build/site", withIntermediateDirectories: true)
try html.write(toFile: ".build/site/index.html", atomically: true, encoding: .utf8)
print("Published \(pages.count) examples to .build/site/index.html")
