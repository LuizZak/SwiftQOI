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

        let capacity = Int(file.width * file.height) * Int(file.channels.rawValue) + QoiHeader.size + QoiEndMarker.size
        var data = Data(capacity: capacity)

        let header = QoiHeader(width: file.width, height: file.height, channels: file.channels, colorspace: file.colorspace)
        header.write(to: &data)

        let hasAlpha = file.channels == .rgba
        var previousPixel = QoiPixel(red: 0, green: 0, blue: 0, alpha: 255)
        var workingPixel = previousPixel
        var run: UInt8 = 0
        var index: [64 of QoiPixel] = .init(repeating: .init())

        for pixelIndex in 0..<file.pixels.count {
            let pixel = file.pixels[pixelIndex]

            workingPixel.red = pixel.red
            workingPixel.green = pixel.green
            workingPixel.blue = pixel.blue

            if hasAlpha {
                workingPixel.alpha = pixel.alpha
            }

            if workingPixel == previousPixel {
                run &+= 1

                if run == 62 || pixelIndex == file.pixels.count - 1 {
                    data.append(QoiStatics.opRunMask | (run &- 1))
                    run = 0
                }
            } else {
                if run > 0 {
                    data.append(QoiStatics.opRunMask | (run &- 1))
                    run = 0
                }

                let indexHash = workingPixel.hash

                if index[unchecked: indexHash] == workingPixel {
                    data.append(QoiStatics.opIndexMask | UInt8(truncatingIfNeeded: indexHash))
                } else {
                    index[unchecked: workingPixel.hash] = workingPixel

                    if workingPixel.alpha == previousPixel.alpha {
                        let vr = Int8(bitPattern: workingPixel.red) &- Int8(bitPattern: previousPixel.red)
                        let vg = Int8(bitPattern: workingPixel.green) &- Int8(bitPattern: previousPixel.green)
                        let vb = Int8(bitPattern: workingPixel.blue) &- Int8(bitPattern: previousPixel.blue)

                        let vg_r = vr &- vg
                        let vg_b = vb &- vg

                        if
                            vr > -3 && vr < 2 &&
                            vg > -3 && vg < 2 &&
                            vb > -3 && vb < 2
                        {
                            let info: UInt8 = (UInt8(vr + 2) << 4) | (UInt8(vg + 2) << 2) | (UInt8(vb + 2))
                            data.append(QoiStatics.opDiffMask | info)
                        }
                        else if
                            vg_r > -9 && vg_r < 8 &&
                            vg > -33 && vg < 32 &&
                            vg_b > -9 && vg_b < 8
                        {
                            let lead: UInt8 = QoiStatics.opLumaMask | UInt8(vg + 32)
                            let trail: UInt8 = UInt8(vg_r + 8) << 4 | UInt8(vg_b + 8)
                            data.append(lead)
                            data.append(trail)
                        } else {
                            data.append(QoiStatics.opRgb)
                            data.append(workingPixel.red)
                            data.append(workingPixel.green)
                            data.append(workingPixel.blue)
                        }
                    } else {
                        data.append(QoiStatics.opRgba)
                        data.append(workingPixel.red)
                        data.append(workingPixel.green)
                        data.append(workingPixel.blue)
                        data.append(workingPixel.alpha)
                    }
                }
            }

            previousPixel = workingPixel
        }

        let endMarker = QoiEndMarker()
        endMarker.write(to: &data)

        return data
    }
}
