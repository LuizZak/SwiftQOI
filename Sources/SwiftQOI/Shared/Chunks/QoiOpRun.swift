import Foundation

struct QoiOpRun: QoiChunkType {
    var signature: UInt8 { QOI_OP_RUN }

    private var storage: UInt8

    /// 6-bit run-length repeating the previous pixel: 1..62
    ///
    /// The run-length is stored with a bias of -1. Note that the run-
    /// lengths 63 and 64 (b111110 and b111111) are illegal as they are
    /// occupied by the QOI_OP_RGB and QOI_OP_RGBA tags.
    var run: UInt8 {
        return (storage & 0b00111111) + 1
    }

    init(run: UInt8) {
        assert(run >= 1 && run <= 62, "run >= 1 && run <= 62")

        self.storage = QOI_OP_RUN | ((run - 1) & 0b00111111)
    }

    func write(to stream: OutputStream) throws {
        let expected = 1
        let written = stream.write(storage.asBytesBigEndian, maxLength: expected)
        
        if written != expected {
            throw QoiError.chunkWriteFailed("Expected to write \(expected) bytes but stream reported writing \(written).")
        }
    }
}
