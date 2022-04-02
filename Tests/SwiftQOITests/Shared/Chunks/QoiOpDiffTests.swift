import XCTest

@testable import SwiftQOI

class QoiOpDiffTests: XCTestCase {
    func testWriteTo() throws {
        let sut = QoiOpDiff(dr: -2, dg: -1, db: 1)

        try assertChunkWrite(sut, [
            0b01_000111,
        ])
    }
}
