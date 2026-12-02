/// Packages the results of decoding a .qoi image.
public struct QoiDecodedImage: Sendable {
    /// The list of pixels within this image.
    public var pixels: [QoiPixel]

    /// The width of this image
    public var width: UInt32

    /// The height of this image
    public var height: UInt32

    /// The channels of this image.
    public var channels: QoiHeader.Channels

    /// The colorspace of this image.
    public var colorspace: QoiHeader.Colorspace
}
