//: [Previous](@previous)

/*:
# 29 — Result builders create Swift DSLs

- Ordinary Swift syntax becomes a declarative input language.
- The builder combines expressions into a final value.
- SwiftUI views and Hummingbird routes use this technique.
*/

@resultBuilder
enum ListBuilder {
    static func buildExpression(_ expression: String) -> [String] {
        [expression]
    }

    static func buildBlock(_ parts: [String]...) -> [String] {
        parts.flatMap { $0 }
    }

    static func buildOptional(_ part: [String]?) -> [String] {
        part ?? []
    }
}

func presentationList(
    @ListBuilder content: () -> [String]
) -> [String] {
    content()
}

let includeAdvancedTopics = true

let chapters = presentationList {
    "The basics"
    "Value semantics"

    if includeAdvancedTopics {
        "Actors"
        "Result builders"
    }
}

for chapter in chapters {
    print("•", chapter)
}

// Hummingbird uses the same idea:
// RouterBuilder { Get("/users") { ... }; Post("/users") { ... } }

//: [Next: Move to Ubuntu](@next)
