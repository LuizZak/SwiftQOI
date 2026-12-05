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
        var workingPixel = previousPixel
        var run: UInt8 = 0
        var index: [64 of QoiPixel] = .init(repeating: .init())

        let capacity = Int(file.width * file.height) * Int(file.channels.rawValue + 1) + QoiHeader.size + QoiEndMarker.size

        let data = Data(rawCapacity: capacity) { pointer in
            let header = QoiHeader(width: file.width, height: file.height, channels: file.channels, colorspace: file.colorspace)
            header.write(to: &pointer)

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

                        // Fast pixel diff checking path is based on: https://github.com/aldanor/qoi-rust/blob/81c14c4b637c326a801e40701460b654d46e8fbe/src/pixel.rs#L143
                        if workingPixel.alpha == previousPixel.alpha {
                            let vg = workingPixel.green &- previousPixel.green
                            let vg_32 = vg &+ 32

                            if vg_32 | 63 == 63 {
                                let vr = workingPixel.red &- previousPixel.red
                                let vb = workingPixel.blue &- previousPixel.blue

                                let vg_r = vr &- vg
                                let vg_b = vb &- vg

                                let (vr_2, vg_2, vb_2) = (vr &+ 2, vg &+ 2, vb &+ 2)

                                if vr_2 | vg_2 | vb_2 | 3 == 3 {
                                    let info: UInt8 = (vr_2 << 4) | (vg_2 << 2) | vb_2

                                    pointer.append(QoiStatics.opDiffMask | info)
                                } else {
                                    let (vg_r_8, vg_b_8) = (vg_r &+ 8, vg_b &+ 8)

                                    if vg_r_8 | vg_b_8 | 15 == 15 {
                                        let lead: UInt8 = QoiStatics.opLumaMask | vg_32
                                        let trail: UInt8 = vg_r_8 << 4 | vg_b_8

                                        pointer.append(lead)
                                        pointer.append(trail)
                                    } else {
                                        pointer.append(QoiStatics.opRgb)
                                        pointer.append(workingPixel.red)
                                        pointer.append(workingPixel.green)
                                        pointer.append(workingPixel.blue)
                                    }
                                }
                            } else {
                                pointer.append(QoiStatics.opRgb)
                                pointer.append(workingPixel.red)
                                pointer.append(workingPixel.green)
                                pointer.append(workingPixel.blue)
                            }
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

            if run > 0 {
                pointer.append(QoiStatics.opRunMask | (run &- 1))
            }

            let endMarker = QoiEndMarker()
            endMarker.write(to: &pointer)
        }

        return data
    }
}
