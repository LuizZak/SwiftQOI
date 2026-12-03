import XCTest
import LibPNG

@testable import SwiftQOI

final class QoiEncoderTests: XCTestCase {
    func testFixtures() throws {
        try assertEncoding("dice")
        try assertEncoding("kodim10")
        try assertEncoding("kodim23")
        try assertEncoding("qoi_logo")
        try assertEncoding("testcard_rgba")
        try assertEncoding("testcard")
        try assertEncoding("wikipedia_008")
    }

    // MARK: Test internals

    private func assertEncoding(_ nameWithoutExtension: String, file: StaticString = #file, line: UInt = #line) throws {
        guard let qoiImagePath = Bundle.module.url(forResource: nameWithoutExtension, withExtension: "qoi") else {
            XCTFail("No .qoi image found with name \(nameWithoutExtension)")
            return
        }

        print("Decoding \(nameWithoutExtension).qoi ...")

        let qoiFileData = try Data(contentsOf: qoiImagePath)
        let qoiImageData = try QoiDecoder.decode(fromData: qoiFileData)

        print("Re-encoding \(nameWithoutExtension).qoi ...")

        let result = try QoiEncoder.encode(qoiImageData)

        XCTAssertTrue(qoiFileData.elementsEqual(result), "Expected encoding to match decoded data")
    }
}
