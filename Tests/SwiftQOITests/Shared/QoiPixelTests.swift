import XCTest

@testable import SwiftQOI

class QoiPixelTests: XCTestCase {
    func testHash() {
        assertHash(0, QoiPixel(red: 0, green: 0, blue: 0, alpha: 0))
        assertHash(2, QoiPixel(red: 2, green: 4, blue: 8, alpha: 16))
        assertHash(38, QoiPixel(red: 255, green: 255, blue: 255, alpha: 255))
        assertHash(52, QoiPixel(red: 0, green: 1, blue: 2, alpha: 3))
        assertHash(14, QoiPixel(red: 1, green: 2, blue: 3, alpha: 4))
        assertHash(26, QoiPixel(red: 3, green: 2, blue: 1, alpha: 0))
    }

    // MARK: Test internals

    private func assertHash(_ expected: Int, _ pixel: QoiPixel, line: UInt = #line) {
        XCTAssertEqual(expected, pixel.hash, line: line)
    }
}
