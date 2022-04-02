import XCTest

@testable import SwiftQOI

class BinaryInteger_ExtTests: XCTestCase {
    func testAsBytes_8bits() {
        assertByteSequencesEqual(
            (0xEF as UInt8).asBytesBigEndian,
            [0xEF]
        )
    }

    func testAsBytes_16bits() {
        assertByteSequencesEqual(
            (0x0123 as UInt16).asBytesBigEndian,
            [0x01, 0x23]
        )
    }

    func testAsBytes_32bits() {
        assertByteSequencesEqual(
            (0x01234567 as UInt32).asBytesBigEndian,
            [0x01, 0x23, 0x45, 0x67]
        )
    }

    func testAsBytes_64bits() {
        assertByteSequencesEqual(
            (0x01234567_89ABCDEF as UInt64).asBytesBigEndian,
            [0x01, 0x23, 0x45, 0x67, 0x89, 0xAB, 0xCD, 0xEF]
        )
    }
}
