import XCTest

@testable import SwiftQOI

class QoiOpRunTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpRun(run: 19)

        try assertStreamableWrite(sut, [
            0b11_010010,
        ])
    }

    func testWriteTo_62() throws {
        let sut = QoiOpRun(run: 62)

        try assertStreamableWrite(sut, [
            0b11_111101,
        ])
    }

    func testReadFrom() throws {
        let result: QoiOpRun = try assertStreamableRead([
            0b11_111101,
        ])

        XCTAssertEqual(result.run, 62)
    }

    func testUnsafeReadFrom() throws {
        let (result, bytesRead) = try assertStreamableUnsafeRead(QoiOpRun.self, [
            0, // Unrelated prefix to test offset parameter
            0b11_111101,
        ], offset: 1)

        XCTAssertEqual(bytesRead, 1)
        XCTAssertEqual(result.run, 62)
    }
}
