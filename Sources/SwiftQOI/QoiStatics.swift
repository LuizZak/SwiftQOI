enum QoiStatics {
    static let opRgb: UInt8 = 0b1111_1110
    static let opRgba: UInt8 = 0b1111_1111
    static let opIndexMask: UInt8 = 0b0000_0000
    static let opDiffMask: UInt8 = 0b0100_0000
    static let opLumaMask: UInt8 = 0b1000_0000
    static let opRunMask: UInt8 = 0b1100_0000

    static let maxPixelCount: UInt32 = 400_000_000
}
