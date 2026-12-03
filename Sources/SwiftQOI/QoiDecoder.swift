import Foundation

public enum QoiDecoder {
    /// Attempts to load a `QoiImage` from a given data object.
    public static func decode(fromData data: Data) throws -> QoiImage {
        if data.count < MemoryLayout<QoiHeader>.size + MemoryLayout<QoiEndMarker>.size {
            throw Error.insufficientLength
        }

        let stream = BinaryStreamReader(data: data)
        let header = try stream.read(QoiHeader.self)

        if header.magic != QoiHeader.magicBytes {
            throw Error.incorrectMagicBytes
        }
        if header.width == 0 {
            throw Error.unexpectedValue("Width must be greater than zero")
        }
        if header.height == 0 {
            throw Error.unexpectedValue("Height must be greater than zero")
        }
        if !QoiHeader.Channels.allCases.contains(header.channels) {
            throw Error.unexpectedValue("Unknown channel value \(header.channels.rawValue)")
        }
        if !QoiHeader.Colorspace.allCases.contains(header.colorspace) {
            throw Error.unexpectedValue("Unknown colorspace value \(header.colorspace.rawValue)")
        }

        let pixelCount = header.width * header.height
        if pixelCount > QoiStatics.maxPixelCount {
            throw Error.unexpectedValue("width * height must not exceed \(QoiStatics.maxPixelCount) (found \(pixelCount))")
        }

        var pixelsProduced = 0
        var pixels: [QoiPixel] = Array(repeating: .init(), count: Int(pixelCount))
        var previousPixel = QoiPixel(red: 0, green: 0, blue: 0, alpha: 255)
        var index: [64 of QoiPixel] = .init(repeating: .init())

        index[previousPixel.hash] = previousPixel

        try pixels.withUnsafeMutableBufferPointer { pixels in
            while pixelsProduced < pixelCount {
                let currentByte = try stream.readByte()

                switch currentByte {
                case QoiStatics.opRgb:
                    previousPixel.red = try stream.readByte()
                    previousPixel.green = try stream.readByte()
                    previousPixel.blue = try stream.readByte()

                    pixels[pixelsProduced] = previousPixel
                    pixelsProduced &+= 1

                    index[unchecked: previousPixel.hash] = previousPixel

                case QoiStatics.opRgba:
                    previousPixel.red = try stream.readByte()
                    previousPixel.green = try stream.readByte()
                    previousPixel.blue = try stream.readByte()
                    previousPixel.alpha = try stream.readByte()

                    pixels[pixelsProduced] = previousPixel
                    pixelsProduced &+= 1

                    index[unchecked: previousPixel.hash] = previousPixel

                default:
                    let leadMask = currentByte & 0b1100_0000

                    switch leadMask {
                    case QoiStatics.opIndexMask:
                        let pixel = index[unchecked: Int(currentByte)]

                        pixels[pixelsProduced] = pixel
                        pixelsProduced &+= 1

                        previousPixel = pixel

                    case QoiStatics.opDiffMask:
                        previousPixel.red   &+= ((currentByte >> 4) & 0b11) &- 2
                        previousPixel.green &+= ((currentByte >> 2) & 0b11) &- 2
                        previousPixel.blue  &+= ((currentByte     ) & 0b11) &- 2

                        pixels[pixelsProduced] = previousPixel
                        pixelsProduced &+= 1

                        index[unchecked: previousPixel.hash] = previousPixel

                    case QoiStatics.opLumaMask:
                        let next = try stream.readByte()

                        let gDiff = (currentByte & 0b0011_1111) &- 32
                        let drDg  = (next >> 4) & 0b1111
                        let dbDg  = (next     ) & 0b1111

                        previousPixel.red   &+= gDiff &- 8 &+ drDg
                        previousPixel.green &+= gDiff
                        previousPixel.blue  &+= gDiff &- 8 &+ dbDg

                        pixels[pixelsProduced] = previousPixel
                        pixelsProduced &+= 1

                        index[unchecked: previousPixel.hash] = previousPixel

                    default:
                        var run = Int(currentByte &- 0b1011_1111) // Equivalent to: (currentByte & 0b0011_1111) + 1
                        run = min(run, Int(pixelCount) - pixelsProduced)

                        pixels[pixelsProduced..<(pixelsProduced + run)].update(repeating: previousPixel)
                        pixelsProduced += run
                    }
                }
            }
        }

        _=try stream.read(QoiEndMarker.self)

        return QoiImage(pixels: pixels, width: header.width, height: header.height, channels: header.channels, colorspace: header.colorspace)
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
