import Foundation

/// A Qoi image file header.
public struct QoiHeader {
    /// Magic bytes; should always be ASCII for 'qoif'.
    public var magic: (CUnsignedChar, CUnsignedChar, CUnsignedChar, CUnsignedChar)

    /// Image width in pixels.
    public var width: UInt32

    /// Image height in pixels.
    public var height: UInt32

    /// Configuration of color channels.
    public var channels: Channels

    /// Configuration of colorspace.
    public var colorspace: Colorspace

    /// Initializes a QOI file header with the given set of parameters.
    public init(width: UInt32, height: UInt32, channels: Channels, colorspace: Colorspace) {
        magic = (
            0x71,
            0x6F,
            0x69,
            0x66
        )

        self.width = width
        self.height = height
        self.channels = channels
        self.colorspace = colorspace
    }
}

extension QoiHeader: QoiStreamable {
    /// Writes the contents of this header to a given output stream.
    func write(to stream: OutputStream) throws {
        func _writeBytes(_ bytes: [UInt8]) -> Int {
            stream.write(bytes, maxLength: bytes.count)
        }

        let expected = 14
        var written: Int = 0
        withUnsafePointer(to: magic) { p in
            p.withMemoryRebound(to: CUnsignedChar.self, capacity: 4) {
                written += stream.write($0, maxLength: 4)
            }
        }
        written += _writeBytes(width.asBytesBigEndian)
        written += _writeBytes(height.asBytesBigEndian)
        written += stream.write([channels.rawValue], maxLength: 1)
        written += stream.write([colorspace.rawValue], maxLength: 1)
        
        if written != expected {
            throw QoiStreamError.chunkWriteFailed("Expected to write \(expected) bytes but stream reported writing \(written).")
        }
    }

    static func read(from stream: InputStream) throws -> Self {
        var storage: [UInt8] = [
            // Magic bytes
            0, 0, 0, 0,
            // Width (big endian)
            0, 0, 0, 0,
            // Height (big endian)
            0, 0, 0, 0,
            // Channels
            0,
            // Colorspace
            0,
        ]
        let expected = storage.count
        let read = stream.read(&storage, maxLength: expected)

        if read != expected {
            throw QoiStreamError.chunkReadFailed("Expected to read \(expected) bytes but stream reported reading \(read).")
        }

        return storage.withUnsafeBufferPointer { pointer in
            return .init(
                width: UInt32(fromBytes: pointer, offset: 4),
                height: UInt32(fromBytes: pointer, offset: 8),
                channels: .init(rawValue: storage[12]),
                colorspace: .init(rawValue: storage[13])
            )
        }
    }

    /// - precondition: `offset + 14 <= bytes.count`
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> QoiHeader {
        assert(offset + 14 <= bytes.count)

        return .init(
            width: UInt32(fromBytes: bytes, offset: offset + 4),
            height: UInt32(fromBytes: bytes, offset: offset + 8),
            channels: .init(rawValue: bytes[offset + 12]),
            colorspace: .init(rawValue: bytes[offset + 13])
        )
    }
}

public extension QoiHeader {
    /// Channels of a Qoi image.
    struct Channels: RawRepresentable, Hashable {
        public var rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }

        /// Red-green-blue channels only.
        public static let rgb: Self = .init(rawValue: 3)

        /// Red-green-blue-alpha channels.
        public static let rgba: Self = .init(rawValue: 4)
    }

    /// Color space of a Qoi image.
    struct Colorspace: RawRepresentable, Hashable {
        public var rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }

        /// sRGB with linear alpha.
        public static let sRGBLinearAlpha: Self = .init(rawValue: 0)
        
        /// All channels linear.
        public static let allLinear: Self = .init(rawValue: 1)
    }
}
