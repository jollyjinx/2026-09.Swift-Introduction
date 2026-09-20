//: [Previous](@previous)

/*:
# 29 — Result builders create Swift DSLs

- Read and run the webpage first.
- Then scroll down to reveal how ordinary Swift builds it.
*/

let includeDeployment = true

let webpage = HTML {
    Head {
        Title("Swift for the whole stack")
    }

    Body {
        Heading1("Swift for the whole stack")
        Paragraph("One language, several environments.")

        if includeDeployment {
            UnorderedList {
                ListItem("macOS")
                ListItem("Linux")
                ListItem("Embedded systems")
            }
        }
    }
}

print(webpage.render())

/*:
## How does that work?

The rest is library code. `HTMLBuilder` rewrites the expressions in each
closure into arrays of `HTMLNode` values.
*/

protocol HTMLNode {
    func render(indentation: Int) -> String
}

extension HTMLNode {
    func render() -> String {
        render(indentation: 0)
    }
}

struct TextNode: HTMLNode {
    let text: String

    func render(indentation: Int) -> String {
        String(repeating: "  ", count: indentation) + text
    }
}

struct Element: HTMLNode {
    let tag: String
    let children: [any HTMLNode]

    func render(indentation: Int) -> String {
        let prefix = String(repeating: "  ", count: indentation)
        let body = children
            .map { $0.render(indentation: indentation + 1) }
            .joined(separator: "\n")

        return """
        \(prefix)<\(tag)>
        \(body)
        \(prefix)</\(tag)>
        """
    }
}

@resultBuilder
enum HTMLBuilder {
    static func buildExpression<Node: HTMLNode>(
        _ expression: Node
    ) -> [any HTMLNode] {
        [expression]
    }

    static func buildBlock(
        _ parts: [any HTMLNode]...
    ) -> [any HTMLNode] {
        parts.flatMap { $0 }
    }

    static func buildOptional(
        _ part: [any HTMLNode]?
    ) -> [any HTMLNode] {
        part ?? []
    }
}

func element(
    _ tag: String,
    @HTMLBuilder content: () -> [any HTMLNode]
) -> Element {
    Element(tag: tag, children: content())
}

func textElement(_ tag: String, _ text: String) -> Element {
    Element(tag: tag, children: [TextNode(text: text)])
}

func HTML(@HTMLBuilder content: () -> [any HTMLNode]) -> Element {
    element("html", content: content)
}

func Head(@HTMLBuilder content: () -> [any HTMLNode]) -> Element {
    element("head", content: content)
}

func Body(@HTMLBuilder content: () -> [any HTMLNode]) -> Element {
    element("body", content: content)
}

func UnorderedList(@HTMLBuilder content: () -> [any HTMLNode]) -> Element {
    element("ul", content: content)
}

func Title(_ text: String) -> Element {
    textElement("title", text)
}

func Heading1(_ text: String) -> Element {
    textElement("h1", text)
}

func Paragraph(_ text: String) -> Element {
    textElement("p", text)
}

func ListItem(_ text: String) -> Element {
    textElement("li", text)
}

// SwiftUI and Hummingbird route declarations use the same language feature.
//: [Next: Move to Ubuntu](@next)
