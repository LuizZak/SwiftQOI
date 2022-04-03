import Foundation

/// A protocol for QOI data that can be read and written to streams.
protocol QoiStreamable {
    /// Requests that the contents of this object be written to a given stream.
    func write(to stream: OutputStream) throws

    /// Reads an instance of this object from a given input stream.
    static func read(from stream: InputStream) throws -> Self

    /// Reads an instance of this object from a given buffer pointer at a given
    /// offset.
    ///
    /// - precondition: `offset > 0`
    static func unsafeRead(from bytes: UnsafeBufferPointer<UInt8>, offset: Int) throws -> Self
}
