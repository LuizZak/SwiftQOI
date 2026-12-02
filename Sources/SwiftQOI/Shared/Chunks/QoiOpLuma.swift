import Foundation

struct QoiOpLuma: QoiChunkType {
    var signature: UInt8 { QOI_OP_LUMA }

    private var storage: UInt16

    private var bytes: (UInt8, UInt8) {
        let bytes = storage.asBytesBigEndian
        return (bytes[0], bytes[1])
    }

    /// 6-bit green channel difference from the previous pixel -32..31
    var diffGreen: Int8 {
        let b = bytes.0 & 0b00111111

        return Int8(bitPattern: b) - 32
    }

    /// 4-bit red channel difference minus green channel difference -8..7
    var drDg: Int8 {
        let b = (bytes.1 & 0b11110000) >> 4

        return Int8(bitPattern: b) - 8
    }

    /// 4-bit blue channel difference minus green channel difference -8..7
    var dbDg: Int8 {
        let b = bytes.1 & 0b00001111

        return Int8(bitPattern: b) - 8
    }

    init(storage: UInt16) {
        self.storage = storage
    }

    init(bytes: (UInt8, UInt8)) {
        self.storage =
            ((UInt16(bytes.0) << 8) & 0xFF00) |
            ((UInt16(bytes.1) << 0) & 0x00FF)
    }

    /// - precondition: diffGreen ~= -32...31 && [drDg, dbDg] ~= -8...7
    init(diffGreen: Int8, drDg: Int8, dbDg: Int8) {
        assert(diffGreen >= -32 && diffGreen <= 31)
        assert(drDg >= -8 && drDg <= 7)
        assert(dbDg >= -8 && dbDg <= 7)

        let b0 = QOI_OP_LUMA |
            (UInt8(diffGreen + 32) & 0b00111111)
        let b1 = (UInt8((drDg + 8) << 4) & 0xF0) | (UInt8(dbDg + 8) & 0x0F)

        self.init(bytes: (b0, b1))
    }

    func write(to stream: OutputStream) throws {
        let expected = 2
        let written = stream.write(storage.asBytesBigEndian, maxLength: expected)
        
        if written != expected {
            throw QoiStreamError.chunkWriteFailed("Expected to write \(expected) bytes but stream reported writing \(written).")
        }
    }

    static func read(from stream: InputStream) throws -> Self {
        var storage: [UInt8] = [0, 0]
        let expected = storage.count
        let read = stream.read(&storage, maxLength: expected)

        if read != expected {
            throw QoiStreamError.chunkReadFailed("Expected to read \(expected) bytes but stream reported reading \(read).")
        }

        return .init(bytes: (storage[0], storage[1]))
    }

    /// - precondition: `offset + 2 <= bytes.count`
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> (Self, bytesRead: Int) {
        precondition(offset >= 0)
        precondition(offset + 2 <= bytes.count)

        return (.init(bytes: (bytes[offset], bytes[offset + 1])), 2)
    }
}
