/// An error raised by a QOI method.
public enum QoiStreamError: Error, CustomStringConvertible {
    /// Writing a chunk to a stream failed.
    case chunkWriteFailed(_ description: @autoclosure () -> String)

    /// Reading a chunk from a stream failed.
    case chunkReadFailed(_ description: @autoclosure () -> String)

    /// Writing a header to a stream failed.
    case headerWriteFailed(_ description: @autoclosure () -> String)

    /// Reading a header from a stream failed.
    case headerReadFailed(_ description: @autoclosure () -> String)

    public var description: String {
        switch self {
        case .chunkWriteFailed(let description),
            .chunkReadFailed(let description),
            .headerWriteFailed(let description),
            .headerReadFailed(let description):
            
            return description()
        }
    }
}
