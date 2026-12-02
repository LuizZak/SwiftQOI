import Foundation

struct QoiOpIndex: QoiChunkType {
    var signature: UInt8 { QOI_OP_INDEX }

    private var storage: UInt8

    /// 6-bit index into the color index array: 0..63
    var index: UInt8 {
        return storage & 0b00111111
    }

    init(storage: UInt8) {
        self.storage = storage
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
            throw QoiStreamError.chunkWriteFailed("Expected to write \(expected) bytes but stream reported writing \(written).")
        }
    }

    static func read(from stream: InputStream) throws -> Self {
        var storage: [UInt8] = [0]
        let expected = storage.count
        let read = stream.read(&storage, maxLength: expected)

        if read != expected {
            throw QoiStreamError.chunkReadFailed("Expected to read \(expected) bytes but stream reported reading \(read).")
        }

        return .init(storage: storage[0])
    }

    /// - precondition: `offset + 1 <= bytes.count`
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> (Self, bytesRead: Int) {
        precondition(offset >= 0)
        precondition(offset + 1 <= bytes.count)

        return (.init(storage: bytes[offset]), 1)
    }
}
