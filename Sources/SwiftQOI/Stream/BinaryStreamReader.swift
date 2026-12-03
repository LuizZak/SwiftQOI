import Foundation

/// Provides a standard interface for reading data from a stream or sequence of
/// bytes to memory-mapped types.
final class BinaryStreamReader {
    private let data: Data
    private var position: Data.Index

    /// The number of bytes in the underlying data object.
    var length: Int {
        data.count
    }

    /// Returns `true` if the read position is currently at the end of the data
    /// range.
    var isEoF: Bool {
        position == data.endIndex
    }

    init(data: Data) {
        self.data = data
        position = 0
    }

    /// Changes the read position to a given index into the underlying data object.
    ///
    /// Throws an error if the position is out of the range `0...self.length`.
    ///
    /// Seeks pointing to the exact end of the stream are allowed but reads from
    /// that point onwards will throw errors.
    func seek(_ position: Data.Index) throws(Error) {
        if position < 0 || position > data.endIndex {
            throw Error.positionOutOfBounds
        }
    }

    /// Attempts to advance the underlying stream by `numberOfBytes`.
    ///
    /// Throws an `Error.positionOutOfBounds` error if the advance leads to a
    /// position greater than `self.length`.
    ///
    /// `numberOfBytes` must be a positive value, >= 0.
    ///
    /// - precondition: `numberOfBytes >= 0`
    func advance(_ numberOfBytes: Int) throws(Error) {
        if position + numberOfBytes > data.endIndex {
            throw Error.positionOutOfBounds
        }

        unsafeAdvance(numberOfBytes)
    }

    /// Reads a given fixed width integer type from the underlying data object,
    /// advancing the read position by the length of the numerical type's footprint
    /// in memory.
    ///
    /// If the length of the type extends past the end of the stream, an
    /// `Error.positionOutOfBounds` error is thrown.
    func read<T: FixedWidthInteger>(_ type: T.Type = T.self) throws(Error) -> T {
        let size = MemoryLayout<T>.size
        try ensureCanReadLength(size)
        defer {
            unsafeAdvance(size)
        }

        return data.withUnsafeBytes { pointer in
            return pointer.load(fromByteOffset: position, as: T.self)
        }
    }

    /// Reads a given `QoiStreamable` type from the underlying data object,
    /// advancing the read position by the number of bytes the object reported
    /// having read.
    ///
    /// If the number of bytes reported as being read is past the end of the stream,
    /// an `Error.positionOutOfBounds` error is thrown.
    func read<T: QoiStreamable>(_ type: T.Type = T.self) throws -> T {
        let (result, bytesRead) = try T.read(from: data, offset: position)
        try advance(bytesRead)
        return result
    }

    func readByte() throws(Error) -> UInt8 {
        guard position < data.count else {
            throw Error.positionOutOfBounds
        }
        defer { position += 1 }
        return data[position]
    }

    /// Raises an `Error.positionOutOfBounds` error if the current stream position
    /// cannot read the given length of bytes without passing out of bounds of the
    /// underlying data object.
    private func ensureCanReadLength(_ length: Int) throws(Error) {
        if self.position + length > self.length {
            throw Error.positionOutOfBounds
        }
    }

    func unsafeAdvance(_ numberOfBytes: Int) {
        position += numberOfBytes
    }

    /// Errors that can be thrown by a `BinaryStreamReader`
    enum Error: Swift.Error {
        /// Error thrown when an attempt to change the position of the stream leads
        /// to an out-of-bounds point.
        case positionOutOfBounds
    }
}
