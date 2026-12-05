import Foundation

/// A Qoi image file header.
public struct QoiHeader: Sendable, BitwiseCopyable {
    public static let size = 14

    public typealias MagicBytes = (CUnsignedChar, CUnsignedChar, CUnsignedChar, CUnsignedChar)

    /// The recognized magic bytes for a QOI image format.
    public static let magicBytes: MagicBytes = (
        0x71, // 'q'
        0x6F, // 'o'
        0x69, // 'i'
        0x66  // 'f'
    )

    /// Magic bytes; should always be ASCII for 'qoif'.
    public var magic: MagicBytes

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
        magic = Self.magicBytes

        self.width = width
        self.height = height
        self.channels = channels
        self.colorspace = colorspace
    }

    /// Initializes a QOI file header with the given set of parameters.
    internal init(magic: MagicBytes, width: UInt32, height: UInt32, channels: Channels, colorspace: Colorspace) {
        self.magic = magic
        self.width = width
        self.height = height
        self.channels = channels
        self.colorspace = colorspace
    }
}

extension QoiHeader: QoiStreamable {
    func write(to stream: OutputStream) throws {
        var written: Int = 0
        withUnsafePointer(to: magic) { p in
            p.withMemoryRebound(to: CUnsignedChar.self, capacity: 4) {
                written += stream.write($0, maxLength: 4)
            }
        }
        written += stream.write(width.asBytesBigEndian, maxLength: 4)
        written += stream.write(height.asBytesBigEndian, maxLength: 4)
        written += stream.write([channels.rawValue], maxLength: 1)
        written += stream.write([colorspace.rawValue], maxLength: 1)

        if written != Self.size {
            throw QoiStreamError.chunkWriteFailed("Expected to write \(Self.size) bytes but stream reported writing \(written).")
        }
    }

    func write(to data: inout Data) {
        withUnsafePointer(to: magic) { pointer in
            pointer.withMemoryRebound(to: UInt8.self, capacity: 4) { pointer in
                data.append(pointer, count: 4)
            }
        }

        data.append(contentsOf: width.asBytesBigEndian)
        data.append(contentsOf: height.asBytesBigEndian)
        data.append(channels.rawValue)
        data.append(colorspace.rawValue)
    }

    func write(to array: inout [UInt8]) {
        array.append(magic.0)
        array.append(magic.1)
        array.append(magic.2)
        array.append(magic.3)

        array.append(contentsOf: width.asBytesBigEndian)
        array.append(contentsOf: height.asBytesBigEndian)
        array.append(channels.rawValue)
        array.append(colorspace.rawValue)
    }

    func write(to rawSpan: inout OutputRawSpan) {
        rawSpan.append(magic.0)
        rawSpan.append(magic.1)
        rawSpan.append(magic.2)
        rawSpan.append(magic.3)

        for byte in width.asBytesBigEndian {
            rawSpan.append(byte)
        }
        for byte in height.asBytesBigEndian {
            rawSpan.append(byte)
        }

        rawSpan.append(channels.rawValue)
        rawSpan.append(colorspace.rawValue)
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
                magic: (
                    UInt8(fromBytes: pointer, offset: 0),
                    UInt8(fromBytes: pointer, offset: 1),
                    UInt8(fromBytes: pointer, offset: 2),
                    UInt8(fromBytes: pointer, offset: 3)
                ),
                width: UInt32(fromBytes: pointer, offset: 4),
                height: UInt32(fromBytes: pointer, offset: 8),
                channels: .init(rawValue: storage[12]),
                colorspace: .init(rawValue: storage[13])
            )
        }
    }

    /// - precondition: `offset + 14 <= bytes.count`
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> (Self, bytesRead: Int) {
        assert(offset + Self.size <= bytes.count)

        return (
            .init(
                magic: (
                    UInt8(fromBytes: bytes, offset: offset + 0),
                    UInt8(fromBytes: bytes, offset: offset + 1),
                    UInt8(fromBytes: bytes, offset: offset + 2),
                    UInt8(fromBytes: bytes, offset: offset + 3)
                ),
                width: UInt32(fromBytes: bytes, offset: offset + 4),
                height: UInt32(fromBytes: bytes, offset: offset + 8),
                channels: .init(rawValue: bytes[offset + 12]),
                colorspace: .init(rawValue: bytes[offset + 13])
            ),
            bytesRead: Self.size
        )
    }
}

public extension QoiHeader {
    /// Channels of a Qoi image.
    struct Channels: RawRepresentable, Hashable, CaseIterable, Sendable, BitwiseCopyable {
        public var rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }

        /// Red-green-blue channels only.
        public static let rgb: Self = .init(rawValue: 3)

        /// Red-green-blue-alpha channels.
        public static let rgba: Self = .init(rawValue: 4)

        /// Returns all recognized channel values.
        public static let allCases: [Self] = [
            .rgb,
            .rgba,
        ]
    }

    /// Color space of a Qoi image.
    struct Colorspace: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
        public var rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }

        /// sRGB with linear alpha.
        public static let sRGBLinearAlpha: Self = .init(rawValue: 0)

        /// All channels linear.
        public static let allLinear: Self = .init(rawValue: 1)

        /// Returns all recognized colorspace values.
        public static let allCases: [Self] = [
            .sRGBLinearAlpha,
            .allLinear,
        ]
    }
}
