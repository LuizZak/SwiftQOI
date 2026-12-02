import XCTest

@testable import SwiftQOI

class QoiOpIndexTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpIndex(index: 19)

        try assertStreamableWrite(sut, [
            0b00_010011
        ])
    }

    func testWriteTo_63() throws {
        let sut = QoiOpIndex(index: 63)

        try assertStreamableWrite(sut, [
            0b00_111111,
        ])
    }

    func testReadFrom() throws {
        let result: QoiOpIndex = try assertStreamableRead([
            0b00_111111,
        ])

        XCTAssertEqual(result.index, 63)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiOpIndex.self, [
            0, // Unrelated prefix to test offset parameter
            0b00_111111,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 1)
        XCTAssertEqual(result.index, 63)
    }
}
