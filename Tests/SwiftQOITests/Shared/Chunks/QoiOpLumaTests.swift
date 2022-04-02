import XCTest

@testable import SwiftQOI

class QoiOpLumaTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpLuma(diffGreen: -20, drDg: -6, dbDg: 5)

        try assertChunkWrite(sut, [
            0b10_001100,
            0b0010_1101,
        ])
    }
}
