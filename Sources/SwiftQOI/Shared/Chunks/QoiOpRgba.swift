import Foundation

struct QoiOpRgba: QoiChunkType {
    var signature: UInt8 { QOI_OP_RGBA }

    private var storage: UInt32

    var red: UInt8 { UInt8((storage >> 24) & 0xFF) }
    var green: UInt8 { UInt8((storage >> 16) & 0xFF) }
    var blue: UInt8 { UInt8((storage >> 8) & 0xFF) }
    var alpha: UInt8 { UInt8(storage & 0xFF) }

    init(storage: UInt32) {
        self.storage = storage
    }

    init(red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8) {
        self.storage =
            ((UInt32(red) << 24) & 0xFF000000) |
            ((UInt32(green) << 16) & 0x00FF0000) |
            ((UInt32(blue) << 8) & 0x0000FF00) |
            (UInt32(alpha) & 0x000000FF)
    }

    func write(to stream: OutputStream) throws {
        let expected = 5
        let bytes: [UInt8] = [
            QOI_OP_RGBA,
        ] + storage.asBytesBigEndian
        assert(bytes.count == expected, "bytes.count == expected")
        let written = stream.write(bytes, maxLength: expected)
        
        if written != expected {
            throw QoiStreamError.chunkWriteFailed("Expected to write \(expected) bytes but stream reported writing \(written).")
        }
    }

    static func read(from stream: InputStream) throws -> Self {
        var storage: [UInt8] = [0, 0, 0, 0, 0]
        let expected = storage.count
        let read = stream.read(&storage, maxLength: expected)

        if read != expected {
            throw QoiStreamError.chunkReadFailed("Expected to read \(expected) bytes but stream reported reading \(read).")
        }

        return .init(storage: 
            (UInt32(storage[1]) << 24) |
            (UInt32(storage[2]) << 16) |
            (UInt32(storage[3]) << 8) |
            (UInt32(storage[4]))
        )
    }

    /// - precondition: `offset + 5 <= bytes.count`
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> (Self, bytesRead: Int) {
        precondition(offset >= 0)
        precondition(offset + 5 <= bytes.count)

        return (
            .init(storage:
                (UInt32(bytes[offset + 1]) << 24) |
                (UInt32(bytes[offset + 2]) << 16) |
                (UInt32(bytes[offset + 3]) << 8) |
                (UInt32(bytes[offset + 4]) << 0)
            ),
            bytesRead: 5
        )
    }
}
