import XCTest

@testable import SwiftQOI

class QoiOpRgbaTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpRgba(red: 0x01, green: 0x23, blue: 0x45, alpha: 0x67)

        try assertStreamableWrite(sut, [
            0b11111111,
            0x01,
            0x23,
            0x45,
            0x67,
        ])
    }

    func testReadFrom() throws {
        let result: QoiOpRgba = try assertStreamableRead([
            0b11111111,
            0x01,
            0x23,
            0x45,
            0x67,
        ])

        XCTAssertEqual(result.red, 0x01)
        XCTAssertEqual(result.green, 0x23)
        XCTAssertEqual(result.blue, 0x45)
        XCTAssertEqual(result.alpha, 0x67)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiOpRgba.self, [
            0, // Unrelated prefix to test offset parameter
            0b11111111,
            0x01,
            0x23,
            0x45,
            0x67,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 5)
        XCTAssertEqual(result.red, 0x01)
        XCTAssertEqual(result.green, 0x23)
        XCTAssertEqual(result.blue, 0x45)
        XCTAssertEqual(result.alpha, 0x67)
    }
}
