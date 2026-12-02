import Foundation

final class BinaryStreamWriter {
    var data: Data

    init() {
        data = Data()
    }

    func writeByte(_ byte: UInt8) {
        data.append(byte)
    }

    func write<Streamable: QoiStreamable>(_ value: Streamable) {

    }
}
