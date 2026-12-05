import Foundation

public enum QoiEncoder {
    /// Attempts to encode a given `QoiImage` into a Data object.
    public static func encode(_ file: QoiImage) throws(QoiStreamError) -> Data {
        guard file.width > 0 && file.height > 0 else {
            throw QoiStreamError.headerWriteFailed("File must have non-zero width and height values")
        }
        guard file.pixels.count == file.width * file.height else {
            throw QoiStreamError.headerWriteFailed("Expected pixel count to be width * height (\(file.width * file.height)) but found \(file.pixels.count) instead")
        }
        guard QoiHeader.Colorspace.allCases.contains(file.colorspace) else {
            throw QoiStreamError.headerWriteFailed("Unknown color space format specifier \(file.colorspace)")
        }
        guard QoiHeader.Channels.allCases.contains(file.channels) else {
            throw QoiStreamError.headerWriteFailed("Unknown channel format specifier \(file.channels)")
        }

        let pixelCount = file.width * file.height
        if pixelCount > QoiStatics.maxPixelCount {
            throw QoiStreamError.headerWriteFailed("width * height must not exceed \(QoiStatics.maxPixelCount) (found \(pixelCount))")
        }

        let hasAlpha = file.channels == .rgba
        var previousPixel = QoiPixel(red: 0, green: 0, blue: 0, alpha: 255)
        var run: UInt8 = 0
        var index: [64 of QoiPixel] = .init(repeating: .init())

        let capacity = Int(file.width * file.height) * Int(file.channels.rawValue + 1) + QoiHeader.size + QoiEndMarker.size

        let data = Data(rawCapacity: capacity) { pointer in
            let header = QoiHeader(width: file.width, height: file.height, channels: file.channels, colorspace: file.colorspace)
            header.write(to: &pointer)

            if hasAlpha {
                for workingPixel in file.pixels {
                    if workingPixel == previousPixel {
                        run &+= 1

                        if run == 62 {
                            pointer.append(QoiStatics.opRunMask | (run &- 1))
                            run = 0
                        }
                    } else {
                        if run > 0 {
                            pointer.append(QoiStatics.opRunMask | (run &- 1))
                            run = 0
                        }

                        let indexHash = workingPixel.hash

                        if index[unchecked: indexHash] == workingPixel {
                            pointer.append(QoiStatics.opIndexMask | UInt8(truncatingIfNeeded: indexHash))
                        } else {
                            index[unchecked: indexHash] = workingPixel

                            if workingPixel.alpha == previousPixel.alpha {
                                workingPixel.encode(to: &pointer, previousPixel: previousPixel)
                            } else {
                                pointer.append(QoiStatics.opRgba)
                                pointer.append(workingPixel.red)
                                pointer.append(workingPixel.green)
                                pointer.append(workingPixel.blue)
                                pointer.append(workingPixel.alpha)
                            }
                        }
                    }

                    previousPixel = workingPixel
                }
            } else {
                for var workingPixel in file.pixels {
                    workingPixel.alpha = 255

                    if workingPixel == previousPixel {
                        run &+= 1

                        if run == 62 {
                            pointer.append(QoiStatics.opRunMask | (run &- 1))
                            run = 0
                        }
                    } else {
                        if run > 0 {
                            pointer.append(QoiStatics.opRunMask | (run &- 1))
                            run = 0
                        }

                        let indexHash = workingPixel.hash

                        if index[unchecked: indexHash] == workingPixel {
                            pointer.append(QoiStatics.opIndexMask | UInt8(truncatingIfNeeded: indexHash))
                        } else {
                            index[unchecked: indexHash] = workingPixel

                            workingPixel.encode(to: &pointer, previousPixel: previousPixel)
                        }
                    }

                    previousPixel = workingPixel
                }
            }

            if run > 0 {
                pointer.append(QoiStatics.opRunMask | (run &- 1))
            }

            let endMarker = QoiEndMarker()
            endMarker.write(to: &pointer)
        }

        return data
    }
}
