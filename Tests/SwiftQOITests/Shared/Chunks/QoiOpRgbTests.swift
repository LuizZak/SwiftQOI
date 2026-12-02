import XCTest

@testable import SwiftQOI

class QoiOpRgbTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpRgb(red: 0x01, green: 0x23, blue: 0x45)

        try assertStreamableWrite(sut, [
            0b11111110,
            0x01,
            0x23,
            0x45,
        ])
    }

    func testReadFrom() throws {
        let result: QoiOpRgb = try assertStreamableRead([
            0b11111111,
            0x01,
            0x23,
            0x45,
        ])

        XCTAssertEqual(result.red, 0x01)
        XCTAssertEqual(result.green, 0x23)
        XCTAssertEqual(result.blue, 0x45)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiOpRgb.self, [
            0, // Unrelated prefix to test offset parameter
            0b11111111,
            0x01,
            0x23,
            0x45,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 4)
        XCTAssertEqual(result.red, 0x01)
        XCTAssertEqual(result.green, 0x23)
        XCTAssertEqual(result.blue, 0x45)
    }
}
