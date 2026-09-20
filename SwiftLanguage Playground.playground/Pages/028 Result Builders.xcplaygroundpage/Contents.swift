/*:
# 28 — Result Builders

Result builders combine expressions in a closure into a composed value.
Run the HTML declaration, then reveal its implementation below.
*/

let ada = User(name: "Ada", email: nil)

let webpage = HTML {
    Heading1("User directory")
    Paragraph(greeting(for: ada))
}

print(webpage.render())

/*:
## Supporting Declarations
*/

struct User {
    let name: String
    let email: String?
}

func greeting(for user: User) -> String {
    guard let email = user.email else {
        return "Hello, \(user.name)."
    }
    return "Hello, \(user.name) <\(email)>."
}

/*:
## Result Builder Implementation

`buildBlock` combines the expressions into the child array.
*/

// Fixed trusted text for this presentation example.
public struct HTMLNode {
    let markup: String
    public func render() -> String { markup }
}

@resultBuilder
public enum HTMLBuilder {
    public static func buildBlock(_ children: HTMLNode...) -> [HTMLNode] {
        children
    }
}

public func HTML(@HTMLBuilder content: () -> [HTMLNode]) -> HTMLNode {
    HTMLNode(markup: "<html>" + content().map { $0.render() }.joined() + "</html>")
}

public func Heading1(_ text: String) -> HTMLNode {
    HTMLNode(markup: "<h1>" + text + "</h1>")
}

public func Paragraph(_ text: String) -> HTMLNode {
    HTMLNode(markup: "<p>" + text + "</p>")
}

//: [Previous](@previous)
//: [Next: Regular Expressions](@next)
