import XCTest

@testable import SwiftQOI

class QoiEndMarkerTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiEndMarker()

        try assertStreamableWrite(sut, [
            0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
        ])
    }

    func testReadFrom() throws {
        let result: QoiEndMarker = try assertStreamableRead([
            0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
        ])

        XCTAssertEqual(result.padding.0, 0)
        XCTAssertEqual(result.padding.1, 0)
        XCTAssertEqual(result.padding.2, 0)
        XCTAssertEqual(result.padding.3, 0)
        XCTAssertEqual(result.padding.4, 0)
        XCTAssertEqual(result.padding.5, 0)
        XCTAssertEqual(result.padding.6, 0)
        XCTAssertEqual(result.padding.7, 1)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiEndMarker.self, [
            0, // Unrelated prefix to test offset parameter
            0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 8)
        XCTAssertEqual(result.padding.0, 0)
        XCTAssertEqual(result.padding.1, 0)
        XCTAssertEqual(result.padding.2, 0)
        XCTAssertEqual(result.padding.3, 0)
        XCTAssertEqual(result.padding.4, 0)
        XCTAssertEqual(result.padding.5, 0)
        XCTAssertEqual(result.padding.6, 0)
        XCTAssertEqual(result.padding.7, 1)
    }
}
