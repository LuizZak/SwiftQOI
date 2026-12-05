import Foundation

/// A padding structure of 8 bytes that suffixes every QOI image file.
/// Is always `0x00_00_00_00_00_00_00_01`.
struct QoiEndMarker: QoiStreamable {
    static let size = 8

    let padding: (UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8, UInt8) = (
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x01
    )

    func write(to stream: OutputStream) throws {
        let result = withUnsafePointer(to: padding) { pointer in
            pointer.withMemoryRebound(to: UInt8.self, capacity: 8) { pointer in
                stream.write(pointer, maxLength: 8)
            }
        }

        if result != 8 {
            throw QoiStreamError.chunkWriteFailed("Expected to write 8 bytes but wrote \(result)")
        }
    }

    func write(to data: inout Data) {
        withUnsafePointer(to: padding) { pointer in
            pointer.withMemoryRebound(to: UInt8.self, capacity: 8) { pointer in
                data.append(pointer, count: 8)
            }
        }
    }

    func write(to array: inout [UInt8]) {
        array.append(padding.0)
        array.append(padding.1)
        array.append(padding.2)
        array.append(padding.3)
        array.append(padding.4)
        array.append(padding.5)
        array.append(padding.6)
        array.append(padding.7)
    }

    func write(to rawSpan: inout OutputRawSpan) {
        rawSpan.append(padding.0)
        rawSpan.append(padding.1)
        rawSpan.append(padding.2)
        rawSpan.append(padding.3)
        rawSpan.append(padding.4)
        rawSpan.append(padding.5)
        rawSpan.append(padding.6)
        rawSpan.append(padding.7)
    }

    static func read(from stream: InputStream) throws -> QoiEndMarker {
        var bytes: [UInt8] = .init(repeating: 0, count: 8)
        let length = stream.read(&bytes, maxLength: 8)

        if length != 8 {
            throw QoiStreamError.chunkReadFailed("Expected 8 bytes for end marker")
        }
        if bytes != [0, 0, 0, 0, 0, 0, 0, 1] {
            throw QoiStreamError.chunkReadFailed("Expected end marker bytes, but found \(bytes) instead")
        }

        return QoiEndMarker()
    }

    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> (QoiEndMarker, bytesRead: Int) {
        if bytes.count < offset + 8 {
            throw QoiStreamError.chunkReadFailed("Stream too short for end marker")
        }

        let expected: [UInt8] = [0, 0, 0, 0, 0, 0, 0, 1]
        let markerBytes = Array(bytes[offset..<(offset + 8)])
        if markerBytes != expected {
            throw QoiStreamError.chunkReadFailed("Expected end marker bytes, but found \(markerBytes) instead")
        }

        return (QoiEndMarker(), 8)
    }
}
