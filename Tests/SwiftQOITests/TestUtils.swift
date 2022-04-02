import XCTest

func assertByteSequencesEqual(
    _ actual: [UInt8],
    _ expected: [UInt8],
    file: StaticString = #file,
    line: UInt = #line
) {
    let formatBytes = formatByteSequence(actual)
    let formatExpected = formatByteSequence(expected)

    XCTAssertEqual(
        actual, expected,
        "actual \(formatBytes) != expected \(formatExpected)",
        file: file,
        line: line
    )
}

func formatByteSequence(_ seq: [UInt8]) -> String {
    "[\(seq.map(formatToBits).joined(separator: ", "))]"
}

func formatToBits<I: BinaryInteger>(_ input: I) -> String {
    var binary =
        String(input, radix: 2)
    let length = input.bitWidth

    if binary.count != length {
        binary = String(repeating: "0", count: length - binary.count) + binary
    }
    
    return "0b\(binary)"
}
