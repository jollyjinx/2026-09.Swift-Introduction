/*
# 32 — Macros and Observation

Macros generate Swift code at compile time. An attached macro uses @;
a freestanding macro uses #. Later, @Test and #expect show both forms.

@Observable adds property access and mutation tracking to a class.
Observation ships with Swift on Linux too; this example needs no SwiftUI.
*/

import Observation

@Observable
final class UserProfile {
    var name = "Ada"
    var email: String?
}

let user = UserProfile()

withObservationTracking {
    print("Name: \(user.name)")
} onChange: {
    print("The observed name is about to change")
}

user.email = "ada@example.com" // Not read in the tracking closure.
user.name = "Grace"            // Fires the callback before this change.
print("Name: \(user.name)")

user.name = "Margaret"         // Tracking fires only once; register again to continue.
print("Name: \(user.name)")

/*
## Supporting Declarations

Expand @Observable in the editor to reveal the generated code.
It supplies Observable conformance, a registrar, and tracked accessors.
The spelling resembles @Argument, but @Observable is a macro, not a
property wrapper. Observation does not provide actor isolation.
*/

