/*:
# 10 — Enums and Error

An enum names distinct cases. Conforming to `Error` allows its values to be thrown.
*/

enum UserInputError: Error {
    case emptyName
}

let problem = UserInputError.emptyName
print(problem)

//: [Previous](@previous)
//: [Next: Throwing Functions](@next)
