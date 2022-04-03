import Foundation

/// A protocol for QOI data that can be read and written to streams.
protocol QoiStreamable {
    /// Requests that the contents of this object be written to a given stream.
    func write(to stream: OutputStream) throws

    /// Reads an instance of this object from a given input stream.
    static func read(from stream: InputStream) throws -> Self
}
