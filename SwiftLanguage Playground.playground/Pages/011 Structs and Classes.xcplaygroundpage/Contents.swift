//: [Previous](@previous)

/*:
# 11 — Values and identities

- Struct assignment creates an independent value.
- Class assignment shares one identity.
- Prefer value types unless shared identity is the model.
*/

struct UserProfile {
    var name: String
}

var originalProfile = UserProfile(name: "Ada")
var copiedProfile = originalProfile
copiedProfile.name = "Grace"

print(originalProfile.name)
print(copiedProfile.name)

final class Session {
    var currentUser: String

    init(currentUser: String) {
        self.currentUser = currentUser
    }
}

let firstReference = Session(currentUser: "Ada")
let secondReference = firstReference
secondReference.currentUser = "Grace"

print(firstReference.currentUser)
print(firstReference === secondReference)

//: [Next: Properties and methods](@next)
