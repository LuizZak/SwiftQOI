import Foundation

public enum QoiDecoder {
    static let opRgb: UInt8 = 0b1111_1110
    static let opRgba: UInt8 = 0b1111_1111

    /// Attempts to load a QOI image from a given data object synchronously.
    public static func load(fromData data: Data) throws -> QoiDecodedImage {
        if data.count < MemoryLayout<QoiHeader>.size + MemoryLayout<QoiEndMarker>.size {
            throw Error.insufficientLength
        }

        let stream = BinaryStreamReader(data: data)
        let header = try stream.read(QoiHeader.self)

        if header.magic != QoiHeader.magicBytes {
            throw Error.incorrectMagicBytes
        }
        if header.width == 0 {
            throw Error.unexpectedValue("width == 0")
        }
        if header.height == 0 {
            throw Error.unexpectedValue("height == 0")
        }
        if !QoiHeader.Channels.allCases.contains(header.channels) {
            throw Error.unexpectedValue("unknown channel value \(header.channels.rawValue)")
        }
        if !QoiHeader.Colorspace.allCases.contains(header.colorspace) {
            throw Error.unexpectedValue("unknown colorspace value \(header.colorspace.rawValue)")
        }

        let pixelCount = header.width * header.height
        var pixelsProduced = 0
        var pixels: [QoiPixel] = Array(repeating: .init(), count: Int(pixelCount))
        var previousPixel = QoiPixel(red: 0, green: 0, blue: 0, alpha: 255)
        var index = PixelSeenList()

        while pixelsProduced < pixelCount {
            let currentByte = try stream.readByte()

            switch currentByte {
            case opRgb:
                previousPixel.red = try stream.readByte()
                previousPixel.green = try stream.readByte()
                previousPixel.blue = try stream.readByte()

                pixels[pixelsProduced] = previousPixel
                pixelsProduced += 1

                index.store(previousPixel)

            case opRgba:
                previousPixel.red = try stream.readByte()
                previousPixel.green = try stream.readByte()
                previousPixel.blue = try stream.readByte()
                previousPixel.alpha = try stream.readByte()

                pixels[pixelsProduced] = previousPixel
                pixelsProduced += 1

                index.store(previousPixel)

            default:
                let leadMask = currentByte & 0b1100_0000

                switch leadMask {
                // QOI_OP_INDEX
                case 0b0000_0000:
                    let pixel = index.fetch(Int(currentByte))

                    pixels[pixelsProduced] = pixel
                    pixelsProduced += 1

                    previousPixel = pixel

                // QOI_OP_DIFF
                case 0b0100_0000:
                    previousPixel.red   &+= ((currentByte >> 4) & 0b11) &- 2
                    previousPixel.green &+= ((currentByte >> 2) & 0b11) &- 2
                    previousPixel.blue  &+= ((currentByte     ) & 0b11) &- 2

                    pixels[pixelsProduced] = previousPixel
                    pixelsProduced += 1

                    index.store(previousPixel)

                // QOI_OP_LUMA
                case 0b1000_0000:
                    let next = try stream.readByte()

                    let gDiff = UInt8(currentByte & 0b0011_1111) &- 32
                    let drDg = (next >> 4) & 0b1111
                    let dbDg = (next     ) & 0b1111

                    previousPixel.red   &+= gDiff &- 8 &+ drDg
                    previousPixel.green &+= gDiff
                    previousPixel.blue  &+= gDiff &- 8 &+ dbDg

                    pixels[pixelsProduced] = previousPixel
                    pixelsProduced += 1

                    index.store(previousPixel)

                // QOI_OP_RUN
                case 0b1100_0000:
                    let run = (currentByte & 0b0011_1111) + 1

                    for _ in 0..<run {
                        pixels[pixelsProduced] = previousPixel
                        pixelsProduced += 1
                    }

                default:
                    fatalError("Unreachable branch unexpectedly reached")
                }
            }
        }

        _=try stream.read(QoiEndMarker.self)

        return QoiDecodedImage(pixels: pixels, width: header.width, height: header.height, channels: header.channels, colorspace: header.colorspace)
    }

    /// Represents an error produced by `QoiDecoder`.
    public enum Error: Swift.Error {
        /// Raised when the data that was read is less than 22 bytes long (size
        /// of QOI header + padding suffix)
        case insufficientLength

        /// The first four bytes of the data stream did not match the expected
        /// magic bytes ['q', 'o', 'i', 'f']
        case incorrectMagicBytes

        /// Generic case for a value in the byte stream having an unexpected value.
        case unexpectedValue(_ description: String)
    }
}
