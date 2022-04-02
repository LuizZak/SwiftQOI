import XCTest

@testable import SwiftQOI

class QoiOpRgbTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpRgb(red: 0x01, green: 0x23, blue: 0x45)

        try assertChunkWrite(sut, [
            0b11111110,
            0x01,
            0x23,
            0x45,
        ])
    }
}
