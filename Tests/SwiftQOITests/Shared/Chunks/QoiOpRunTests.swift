import XCTest

@testable import SwiftQOI

class QoiOpRunTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpRun(run: 19)

        try assertChunkWrite(sut, [
            0b11_010010,
        ])
    }

    func testWriteTo_62() throws {
        let sut = QoiOpRun(run: 62)

        try assertChunkWrite(sut, [
            0b11_111101,
        ])
    }
}
