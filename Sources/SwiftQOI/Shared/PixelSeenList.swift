/// A 64-length array of previously seen pixels used by the encoder and decoder.
internal struct PixelSeenList {
    var array: [QoiPixel] = .init(repeating: .init(), count: 64)

    

    private func indexPosition(for pixel: QoiPixel) -> Int32 {
        let hash = (CInt(pixel.red) * 3 + CInt(pixel.green) * 5 + CInt(pixel.blue) * 7 + CInt(pixel.alpha) * 11) % 64
        return hash
    }
}
