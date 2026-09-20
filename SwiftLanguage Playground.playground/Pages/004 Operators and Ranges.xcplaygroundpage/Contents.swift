//: [Previous](@previous)

/*:
# 4 — Operators and ranges

- Operators stay familiar.
- Closed and half-open ranges make boundaries visible.
- Pattern matching also works as an operator.
*/

let completed = 7
let total = 10
let progress = Double(completed) / Double(total)

print("progress:", progress)

for number in 1...3 {
    print("closed range:", number)
}

let names = ["Ada", "Grace", "Barbara"]
for index in 0..<names.count {
    print(index, names[index])
}

let load = 73
if 0...79 ~= load {
    print("capacity available")
}

//: [Next: Strings](@next)
