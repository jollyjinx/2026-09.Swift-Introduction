/*:
# 30 — Property Wrappers and Argument Parser

Property wrappers attach reusable behavior to stored properties. Argument Parser uses them to declare command-line arguments.

Package excerpt from `swift-talk-client`:

```swift
@Flag var json = false
@Argument var name: String?
```

`--json` selects JSON output. The optional positional argument supplies a user name. Run the command in the package to see its generated help.
*/

print("swift run swift-talk-client --help")

//: [Previous](@previous)
//: [Next: Request and Response Models](@next)
