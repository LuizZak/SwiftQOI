import Foundation

struct QoiOpIndex: QoiChunkType {
    var signature: UInt8 { QOI_OP_INDEX }

    private var storage: UInt8

    /// 6-bit index into the color index array: 0..63
    var index: UInt8 {
        return storage & 0b00111111
    }

    /// - precondition: [index] ~= 0...63
    init(index: UInt8) {
        assert(index <= 63, "index <= 63")

        self.storage = QOI_OP_INDEX | (index & 0b00111111)
    }

    func write(to stream: OutputStream) throws {
        let expected = 1
        let written = stream.write(storage.asBytesBigEndian, maxLength: expected)
        
        if written != expected {
            throw QoiError.chunkWriteFailed("Expected to write \(expected) bytes but stream reported writing \(written).")
        }
    }
}
