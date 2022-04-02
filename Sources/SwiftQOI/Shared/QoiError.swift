/// An error raised by a QOI method.
public enum QoiError: Error, CustomStringConvertible {
    /// Writing a chunk to a stream failed.
    case chunkWriteFailed(_ description: @autoclosure () -> String)

    /// Writing a header to a stream failed.
    case headerWriteFailed(_ description: @autoclosure () -> String)

    public var description: String {
        switch self {
        case .chunkWriteFailed(let description),
            .headerWriteFailed(let description):
            return description()
        }
    }
}
