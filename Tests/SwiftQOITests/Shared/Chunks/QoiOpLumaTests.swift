import XCTest

@testable import SwiftQOI

class QoiOpLumaTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpLuma(diffGreen: -20, drDg: -6, dbDg: 5)

        try assertStreamableWrite(sut, [
            0b10_001100,
            0b0010_1101,
        ])
    }

    func testReadFrom() throws {
        let result: QoiOpLuma = try assertStreamableRead([
            0b10_001100,
            0b0010_1101,
        ])

        XCTAssertEqual(result.diffGreen, -20)
        XCTAssertEqual(result.drDg, -6)
        XCTAssertEqual(result.dbDg, 5)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiOpLuma.self, [
            0, // Unrelated prefix to test offset parameter
            0b10_001100,
            0b0010_1101,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 2)
        XCTAssertEqual(result.diffGreen, -20)
        XCTAssertEqual(result.drDg, -6)
        XCTAssertEqual(result.dbDg, 5)
    }
}
