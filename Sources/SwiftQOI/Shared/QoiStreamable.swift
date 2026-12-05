import Foundation

/// A protocol for QOI data that can be read and written to streams.
protocol QoiStreamable {
    /// Requests that the contents of this object be written to a given stream.
    func write(to stream: OutputStream) throws

    /// Requests that the contents of this object be written to a given Data object.
    func write(to data: inout Data)

    /// Reads an instance of this object from a given input stream.
    static func read(from stream: InputStream) throws -> Self

    /// Reads an instance of this object from a given data object at a given offset,
    /// returning the instance that was read along with the number of bytes that
    /// where consumed starting from `offset` to produce the return value.
    ///
    /// - precondition: `offset > 0`.
    static func read(from data: Data, offset: Int) throws -> (Self, bytesRead: Int)

    /// Reads an instance of this object from a given buffer pointer at a given
    /// offset, returning the instance that was read along with the number of bytes
    /// that where consumed starting from `offset` to produce the return value.
    ///
    /// - precondition: `offset > 0`.
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> (Self, bytesRead: Int)
}

extension QoiStreamable {
    static func read(from data: Data, offset: Int) throws -> (Self, bytesRead: Int) {
        try data.withUnsafeBytes { pointer in
            try unsafeRead(from: pointer.bindMemory(to: UInt8.self), offset: offset - data.startIndex)
        }
    }
}
