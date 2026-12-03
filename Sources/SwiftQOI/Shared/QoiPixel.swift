/// A 32-bit QOI image pixel.
public struct QoiPixel: Equatable, Codable, Sendable, BitwiseCopyable {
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
        // Original idea taken from a Rust implementation: https://github.com/aldanor/qoi-rust/blob/81c14c4b637c326a801e40701460b654d46e8fbe/src/pixel.rs#L125
        // credits for the initial idea: @zakarumych
        let cast = UInt64(unsafeBitCast(self, to: UInt32.self).littleEndian)

        let s = ((cast & 0xff00_ff00) << 32) | (cast & 0x00ff_00ff)
        let res = s &* 0x0300_0700_0005_000b

        return Int(res >> 56) & 63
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
