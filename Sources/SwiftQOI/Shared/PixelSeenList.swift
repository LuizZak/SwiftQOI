/// A 64-length array of previously seen pixels used by the encoder and decoder.
internal struct PixelSeenList: Sendable {
    var array: [QoiPixel] = .init(repeating: .init(), count: 64)

    mutating func store(_ pixel: QoiPixel) {
        array[Self.indexPosition(for: pixel)] = pixel
    }

    func fetch(_ index: Int) -> QoiPixel {
        array[index]
    }

    static func indexPosition(for pixel: QoiPixel) -> Int {
        (Int(pixel.red) * 3 + Int(pixel.green) * 5 + Int(pixel.blue) * 7 + Int(pixel.alpha) * 11) & 63
    }
}
