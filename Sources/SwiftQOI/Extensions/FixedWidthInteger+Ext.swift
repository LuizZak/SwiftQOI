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
}
