// Chunk signatures

/// 0b00xxxxxx
internal let QOI_OP_INDEX: UInt8 = 0b00000000
/// 0b01xxxxxx
internal let QOI_OP_DIFF: UInt8  = 0b01000000
/// 0b10xxxxxx
internal let QOI_OP_LUMA: UInt8  = 0b10000000
/// 0b11xxxxxx
internal let QOI_OP_RUN: UInt8   = 0b11000000
/// 0b11111110
internal let QOI_OP_RGB: UInt8   = 0b11111110
/// 0b11111111
internal let QOI_OP_RGBA: UInt8  = 0b11111111
/// 0b11000000
internal let QOI_MASK_2: UInt8   = 0b11000000

/// A chunk from a Qoi image file.
internal enum QoiChunk {
    /// An index into a previously seen pixel list.
    case index(QoiOpIndex)
    case diff(QoiOpDiff)
    case luma(QoiOpLuma)
    case run(QoiOpRun)
    case rgb(QoiOpRgb)
    case rgba(QoiOpRgba)

    /// Fetches the underlying chunk from this enumeration.
    var chunk: QoiChunkType {
        switch self {
        case .index(let c):
            return c
        case .diff(let c):
            return c
        case .luma(let c):
            return c
        case .run(let c):
            return c
        case .rgb(let c):
            return c
        case .rgba(let c):
            return c
        }
    }

    /// Fetches the bitwise signature from the underlying chunk.
    var signature: UInt8 {
        return chunk.signature
    }
}
