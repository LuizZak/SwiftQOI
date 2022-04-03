extension FixedWidthInteger {
    /// Returns a set of bytes that represent the binary representation of this
    /// binary integer.
    /// 
    /// If the byte count is not a multiple of 8, the extra bits trailing the
    /// last byte are padded as 0.
    var asBytesBigEndian: [UInt8] {
        withUnsafeBytes(of: self.bigEndian) { p in
            return Array(p)
        }
    }

    /// Initializes this integer from a given buffer.
    ///
    /// - precondition: ```offset + MemoryLayout<Self>.stride < bytes.count```
    init(fromBytes bytes: UnsafeBufferPointer<UInt8>, offset: Int) {
        let stride = MemoryLayout<Self>.stride
        precondition(offset + stride < bytes.count)

        self = 0
        let copied = withUnsafeMutableBytes(of: &self) { p in
            bytes.copyBytes(to: p, from: offset..<(offset + stride))
        }

        assert(copied == stride)

        self = Self(bigEndian: self)
    }
}
