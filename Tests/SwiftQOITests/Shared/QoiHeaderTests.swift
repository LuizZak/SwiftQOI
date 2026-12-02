import XCTest

@testable import SwiftQOI

class QoiHeaderTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiHeader(width: 12, height: 20, channels: .rgb, colorspace: .allLinear)

        try assertStreamableWrite(sut, [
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
        let result: QoiHeader = try assertStreamableRead([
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

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiHeader.self, [
            0, // Unrelated prefix to test offset parameter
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
        ], offset: 1)

        XCTAssertEqual(bytesRead, 14)
        XCTAssert(result.magic == (0x71, 0x6F, 0x69, 0x66), "\(result.magic)")
        XCTAssertEqual(result.width, 12)
        XCTAssertEqual(result.height, 20)
        XCTAssertEqual(result.channels, .rgb)
        XCTAssertEqual(result.colorspace, .allLinear)
    }
}
