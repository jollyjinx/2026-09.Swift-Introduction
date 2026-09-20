//: [Previous](@previous)

/*:
# 6 — Arrays, sets, and dictionaries

- Collections are strongly typed.
- Arrays preserve order; sets enforce uniqueness.
- Dictionary lookup returns an optional.
*/

var languages = ["Swift", "C", "Rust"]
languages.append("Kotlin")

let uniqueLanguages: Set = ["Swift", "C", "Swift"]
let ports = ["http": 80, "https": 443]

print(languages)
print(uniqueLanguages)

if let httpsPort = ports["https"] {
    print("HTTPS:", httpsPort)
}

var requestCounts: [String: Int] = [:]
requestCounts["/health", default: 0] += 1
requestCounts["/health", default: 0] += 1

print(requestCounts)

//: [Next: Control flow](@next)
