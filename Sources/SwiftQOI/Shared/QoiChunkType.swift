import Foundation

protocol QoiChunkType {
    var signature: UInt8 { get }

    /// Requests that the contents of this chunk be written to a given stream.
    func write(to stream: OutputStream) throws
}
