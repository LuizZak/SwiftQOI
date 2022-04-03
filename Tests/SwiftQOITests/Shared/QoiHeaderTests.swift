import XCTest

@testable import SwiftQOI

class QoiHeaderTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiHeader(width: 12, height: 20, channels: .rgb, colorspace: .allLinear)

        try assertHeaderWrite(sut, [
            // Magic bytes
            0x71,
            0x6F,
            0x69,
            0x66,
            // Width (big endian)
            0x00, 0x00, 0x00, 0x0C,
            // Height (big endian)
            0x00, 0x00, 0x00, 0x14,
            // Channels
            0b0000_0011,
            // Colorspace
            0b0000_0001,
        ])
    }

    func testReadFrom() throws {
        let result = try assertHeaderRead([
            // Magic bytes
            0x71,
            0x6F,
            0x69,
            0x66,
            // Width (big endian)
            0x00, 0x00, 0x00, 0x0C,
            // Height (big endian)
            0x00, 0x00, 0x00, 0x14,
            // Channels
            0b0000_0011,
            // Colorspace
            0b0000_0001,
        ])

        XCTAssert(result.magic == (0x71, 0x6F, 0x69, 0x66), "\(result.magic)")
        XCTAssertEqual(result.width, 12)
        XCTAssertEqual(result.height, 20)
        XCTAssertEqual(result.channels, .rgb)
        XCTAssertEqual(result.colorspace, .allLinear)
    }
}

func assertHeaderWrite(
    _ header: QoiHeader,
    _ expected: [UInt8],
    file: StaticString = #file,
    line: UInt = #line
) throws {
    let stream = OutputStream.toMemory()
    defer {
        stream.close()
    }
    stream.open()

    try header.write(to: stream)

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

func assertHeaderRead(
    _ expected: [UInt8],
    file: StaticString = #file,
    line: UInt = #line
) throws -> QoiHeader {
    let stream = InputStream(data: Data(expected))
    stream.open()
    defer {
        stream.close()
    }

    return try QoiHeader.read(from: stream)
}
