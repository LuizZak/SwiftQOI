import Foundation

struct QoiOpDiff: QoiChunkType {
    var signature: UInt8 { QOI_OP_DIFF }

    private var storage: UInt8

    /// 2-bit red channel difference from the previous pixel -2..1
    var dr: Int8 {
        return Int8((storage >> 4) & 0b00000011) - 2
    }

    /// 2-bit green channel difference from the previous pixel -2..1
    var dg: Int8 {
        return Int8((storage >> 2) & 0b00000011) - 2
    }

    /// 2-bit blue channel difference from the previous pixel -2..1
    var db: Int8 {
        return Int8(storage & 0b00000011) - 2
    }

    init(storage: UInt8) {
        self.storage = storage
    }

    /// - precondition: [dr, dg, db] ~= -2...1
    init(dr: Int8, dg: Int8, db: Int8) {
        precondition(dr >= -2 && dr <= 1)
        precondition(dg >= -2 && dg <= 1)
        precondition(db >= -2 && db <= 1)

        let dr = dr + 2
        let dg = dg + 2
        let db = db + 2

        self.storage =
            QOI_OP_DIFF |
            (UInt8(bitPattern: (dr & 0b11)) << 4) |
            (UInt8(bitPattern: (dg & 0b11)) << 2) |
            (UInt8(bitPattern: (db & 0b11)) << 0)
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
