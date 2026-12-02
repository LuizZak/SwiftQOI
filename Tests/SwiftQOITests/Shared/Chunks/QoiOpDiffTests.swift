import XCTest

@testable import SwiftQOI

class QoiOpDiffTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpDiff(dr: -2, dg: -1, db: 1)

        try assertStreamableWrite(sut, [
            0b01_000111,
        ])
    }

    func testReadFrom() throws {
        let result: QoiOpDiff = try assertStreamableRead([
            0b01_000111,
        ])

        XCTAssertEqual(result.dr, -2)
        XCTAssertEqual(result.dg, -1)
        XCTAssertEqual(result.db, 1)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiOpDiff.self, [
            0, // Unrelated prefix to test offset parameter
            0b01_000111,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 1)
        XCTAssertEqual(result.dr, -2)
        XCTAssertEqual(result.dg, -1)
        XCTAssertEqual(result.db, 1)
    }
}
