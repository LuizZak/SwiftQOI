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
    @_transparent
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

    @_transparent
    func encode(to span: inout OutputRawSpan, previousPixel: QoiPixel) {
        // Fast pixel diff checking path is based on: https://github.com/aldanor/qoi-rust/blob/81c14c4b637c326a801e40701460b654d46e8fbe/src/pixel.rs#L143
        let vg = green &- previousPixel.green
        let vg_32 = vg &+ 32

        if vg_32 | 63 == 63 {
            let vr = red &- previousPixel.red
            let vb = blue &- previousPixel.blue

            let vg_r = vr &- vg
            let vg_b = vb &- vg

            let (vr_2, vg_2, vb_2) = (vr &+ 2, vg &+ 2, vb &+ 2)

            if vr_2 | vg_2 | vb_2 | 3 == 3 {
                let info: UInt8 = (vr_2 << 4) | (vg_2 << 2) | vb_2

                span.append(QoiStatics.opDiffMask | info)
            } else {
                let (vg_r_8, vg_b_8) = (vg_r &+ 8, vg_b &+ 8)

                if vg_r_8 | vg_b_8 | 15 == 15 {
                    let lead: UInt8 = QoiStatics.opLumaMask | vg_32
                    let trail: UInt8 = vg_r_8 << 4 | vg_b_8

                    span.append(lead)
                    span.append(trail)
                } else {
                    span.append(QoiStatics.opRgb)
                    span.append(red)
                    span.append(green)
                    span.append(blue)
                }
            }
        } else {
            span.append(QoiStatics.opRgb)
            span.append(red)
            span.append(green)
            span.append(blue)
        }
    }
}
