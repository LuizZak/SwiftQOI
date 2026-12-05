import XCTest
import LibPNG

@testable import SwiftQOI

final class QoiDecoderTests: XCTestCase {
    func testFixtures() throws {
        try assertImages(name: "dice")
        try assertImages(name: "edgecase")
        try assertImages(name: "kodim10")
        try assertImages(name: "kodim23")
        try assertImages(name: "qoi_logo")
        try assertImages(name: "testcard_rgba")
        try assertImages(name: "testcard")
        try assertImages(name: "wikipedia_008")
    }

    func testDataSlice() throws {
        let data: Data = Data([
            0x00, 0x01, 0x02, // Initial padding bytes
            // Magic bytes
            0x71,
            0x6F,
            0x69,
            0x66,
            // Width (big endian)
            0x00, 0x00, 0x00, 0x01,
            // Height (big endian)
            0x00, 0x00, 0x00, 0x01,
            // Channels
            0b0000_0100,
            // Colorspace
            0b0000_0001,
            // QOI_OP_RGBA
            QoiStatics.opRgba, 0x00, 0x01, 0x02, 0x03,
            // End marker
            0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
        ])

        let dataSlice = data[3...]

        let image = try QoiDecoder.decode(fromData: dataSlice)
        XCTAssertEqual(image.width, 1)
        XCTAssertEqual(image.height, 1)
        XCTAssertEqual(image.channels, .rgba)
        XCTAssertEqual(image.colorspace, .allLinear)
        XCTAssertEqual(image.pixels, [QoiPixel(red: 0, green: 1, blue: 2, alpha: 3)])
    }

    func testDataSlice_tooShort() throws {
        let data: Data = Data([
            0x00, 0x01, 0x02, // Initial padding bytes
            // Magic bytes
            0x71,
            0x6F,
            0x69,
            0x66,
            // Width (big endian)
            0x00, 0x00, 0x00, 0x01,
            // Height (big endian)
            0x00, 0x00, 0x00, 0x01,
            // Channels
            0b0000_0100,
            // Colorspace
            0b0000_0001,
            // QOI_OP_RGBA
            QoiStatics.opRgba, 0x00, 0x01, 0x02, 0x03,
            // End marker
            0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
        ])

        XCTAssertThrowsError(try QoiDecoder.decode(fromData: data[3..<(data.count - 8)]))
        XCTAssertThrowsError(try QoiDecoder.decode(fromData: data[3..<(data.count - 1)]))
    }

    func testPerformance() throws {
        measure {
            do {
                try decode(name: "dice")
                try decode(name: "kodim10")
                try decode(name: "kodim23")
                try decode(name: "qoi_logo")
                try decode(name: "testcard_rgba")
                try decode(name: "testcard")
                try decode(name: "wikipedia_008")
            } catch {
            }
        }
    }

    // MARK: Test internals

    private func assertImages(name nameWithoutExtension: String, file: StaticString = #file, line: UInt = #line) throws {
        guard let qoiImagePath = Bundle.module.url(forResource: nameWithoutExtension, withExtension: "qoi") else {
            XCTFail("No .qoi image found with name \(nameWithoutExtension)")
            return
        }
        guard let pngImagePath = Bundle.module.url(forResource: nameWithoutExtension, withExtension: "png") else {
            XCTFail("No .png image found with name \(nameWithoutExtension)")
            return
        }

        print("Decoding \(nameWithoutExtension).qoi ...")

        let qoiFileData = try Data(contentsOf: qoiImagePath)
        let qoiImageData = try QoiDecoder.decode(fromData: qoiFileData)
        let pngImageData = try readPngFile(pngImagePath.path)

        XCTAssertEqual(Int(qoiImageData.width), pngImageData.width)
        XCTAssertEqual(Int(qoiImageData.height), pngImageData.height)

        let flatQoiBytes: [UInt8] = qoiImageData.pixels.flatMap({ [$0.red, $0.green, $0.blue, $0.alpha] })
        let flatPngBytes: [UInt8] = pngImageData.rows.flatMap({ $0 })

        guard flatQoiBytes.count == flatPngBytes.count else {
            XCTFail("\(nameWithoutExtension): Expected pixel byte count to be the same, but found (QOI bytes: \(flatQoiBytes.count)) != (PNG bytes: \(flatPngBytes.count))")
            return
        }

        if flatQoiBytes != flatPngBytes {
            for i in 0..<flatQoiBytes.count {
                if flatQoiBytes[i] != flatPngBytes[i] {
                    let pixelIndex = i / 4
                    let channelIndex = i % 4

                    let x = pixelIndex % Int(qoiImageData.width)
                    let y = pixelIndex / Int(qoiImageData.width)

                    XCTFail("\(nameWithoutExtension): Found byte at index \(i) (pixel: \(pixelIndex) (x: \(x), y: \(y)) channel: \(channelIndex)) that mismatch: (QOI: \(flatQoiBytes[i])) != (PNG: \(flatPngBytes[i]))")
                    return
                }
            }
        }
    }

    private func decode(name nameWithoutExtension: String) throws {
        guard let qoiImagePath = Bundle.module.url(forResource: nameWithoutExtension, withExtension: "qoi") else {
            XCTFail("No .qoi image found with name \(nameWithoutExtension)")
            return
        }

        let qoiFileData = try Data(contentsOf: qoiImagePath)
        _ = try QoiDecoder.decode(fromData: qoiFileData)
    }
}
