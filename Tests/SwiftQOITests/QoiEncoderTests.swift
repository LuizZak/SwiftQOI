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

    func testPerformance() throws {
        let images: [QoiImage] = try [
            decodeTestImage("dice"),
            decodeTestImage("kodim10"),
            decodeTestImage("kodim23"),
            decodeTestImage("qoi_logo"),
            decodeTestImage("testcard_rgba"),
            decodeTestImage("testcard"),
            decodeTestImage("wikipedia_008"),
        ]

        measure {
            do {
                for image in images {
                    _ = try QoiEncoder.encode(image)
                }
            } catch {
            }
        }
    }

    func testPerformanceProcedural_rgb() throws {
        #if !DEBUG

        let width: UInt32 = 1024
        let height: UInt32 = 1024
        let pixels: [QoiPixel] = (0..<Int(width * height)).map { index in
            QoiPixel(
                red: UInt8(truncatingIfNeeded: index),
                green: UInt8(truncatingIfNeeded: index * 3),
                blue: UInt8(truncatingIfNeeded: index * 5),
                alpha: 255
            )
        }
        let image = QoiImage(pixels: pixels, width: width, height: height, channels: .rgb, colorspace: .sRGBLinearAlpha)

        measure {
            for _ in 0..<10 {
                _ = try? QoiEncoder.encode(image)
            }
        }

        #endif
    }

    func testPerformanceProcedural_rgba() throws {
        #if !DEBUG

        let width: UInt32 = 1024
        let height: UInt32 = 1024
        let pixels: [QoiPixel] = (0..<Int(width * height)).map { index in
            QoiPixel(
                red: UInt8(truncatingIfNeeded: index),
                green: UInt8(truncatingIfNeeded: index * 3),
                blue: UInt8(truncatingIfNeeded: index * 5),
                alpha: UInt8(truncatingIfNeeded: index * 11)
            )
        }
        let image = QoiImage(pixels: pixels, width: width, height: height, channels: .rgba, colorspace: .sRGBLinearAlpha)

        measure {
            for _ in 0..<10 {
                _ = try? QoiEncoder.encode(image)
            }
        }

        #endif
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

        if qoiFileData.count != result.count {
            XCTFail("\(nameWithoutExtension): Expected encoding to match decoded data: expected length: \(qoiFileData.count) != result length: \(result.count)")
        } else {
            let areEqual = qoiFileData.elementsEqual(result)
            if !areEqual {
                for i in 0..<qoiFileData.count {
                    if qoiFileData[i] != result[i] {
                        XCTFail("\(nameWithoutExtension): Expected encoding to match decoded data: expected[\(i)] != result[\(i)]")
                        break
                    }
                }
            }
        }
    }

    private func decodeTestImage(_ nameWithoutExtension: String) throws -> QoiImage {
        let qoiImagePath = try XCTUnwrap(Bundle.module.url(forResource: nameWithoutExtension, withExtension: "qoi"))

        let qoiFileData = try Data(contentsOf: qoiImagePath)
        return try QoiDecoder.decode(fromData: qoiFileData)
    }
}
