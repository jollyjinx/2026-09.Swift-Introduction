//: [Previous](@previous)

/*:
# 20 — Value semantics with copy-on-write

- Arrays, dictionaries, and strings are values.
- Mutation of a copy does not mutate the original.
- Copy-on-write avoids an eager storage copy.
*/

var original = ["modbus", "mqtt"]
var copy = original

print("same storage before mutation:",
      original.withUnsafeBufferPointer { originalBuffer in
          copy.withUnsafeBufferPointer { copyBuffer in
              originalBuffer.baseAddress == copyBuffer.baseAddress
          }
      })

copy.append("swift")

print("original:", original)
print("copy:    ", copy)

var ports = ["http": 80, "https": 443]
var customPorts = ports
customPorts["http"] = 8080

print("ports:       ", ports)
print("customPorts: ", customPorts)

//: [Next: ARC](@next)
