import XCTest

@testable import SwiftQOI

class QoiOpRgbaTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpRgba(red: 0x01, green: 0x23, blue: 0x45, alpha: 0x67)

        try assertChunkWrite(sut, [
            0b11111111,
            0x01,
            0x23,
            0x45,
            0x67,
        ])
    }
}
