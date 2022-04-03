import Foundation

protocol QoiChunkType: QoiStreamable {
    var signature: UInt8 { get }
}
