import XCTest

@testable import SwiftQOI

func assertChunkWrite(
    _ chunk: QoiChunkType,
    _ expected: [UInt8],
    file: StaticString = #file,
    line: UInt = #line
) throws {
    let stream = OutputStream.toMemory()
    defer {
        stream.close()
    }
    stream.open()

    try chunk.write(to: stream)

    guard let data = stream.property(forKey: .dataWrittenToMemoryStreamKey) as? Data else {
        XCTFail(
            "Internal error during write test: OutputStream.toMemory has no Swift.Data property for key dataWrittenToMemoryStreamKey",
            file: file,
            line: line
        )
        return
    }

    let bytes: [UInt8] = .init(data)

    assertByteSequencesEqual(bytes, expected, file: file, line: line)
}

func assertChunkRead<T: QoiChunkType>(
    _ bytes: [UInt8],
    file: StaticString = #file,
    line: UInt = #line
) throws -> T {
    let stream = InputStream(data: Data(bytes))
    stream.open()
    defer {
        stream.close()
    }

    return try T.read(from: stream)
}
