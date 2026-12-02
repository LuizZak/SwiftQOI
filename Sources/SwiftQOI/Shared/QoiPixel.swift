/// A 32-bit QOI image pixel.
public struct QoiPixel: Equatable, Codable, Sendable {
    /// Red channel.
    public var red: UInt8

    /// Green channel.
    public var green: UInt8

    /// Blue channel.
    public var blue: UInt8

    /// Alpha channel.
    ///
    /// - 255 = Opaque
    /// - 0 = Fully transparent
    public var alpha: UInt8

    /// Used during decoding/encoding
    var hash: Int {
        (Int(red) * 3 + Int(green) * 5 + Int(blue) * 7 + Int(alpha) * 11) & 63
    }

    /// Initializes a zeroed-out pixel (red, green, blue, and alpha = 0)
    public init() {
        self.red = 0
        self.green = 0
        self.blue = 0
        self.alpha = 0
    }

    public init(red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8 = 255) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }
}
