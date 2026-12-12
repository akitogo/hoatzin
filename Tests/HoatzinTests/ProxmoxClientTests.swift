import XCTest
@testable import HoatzinCore

final class CertificateProblemTests: XCTestCase {
    private let seen = "AA:BB"
    private let other = "CC:DD"

    func testRefusedCertificateWithoutPinIsNew() {
        guard case .untrustedCertificate(let fingerprint, let changed)? =
                ProxmoxClient.certificateProblem(rejected: true, fingerprint: seen, pinned: nil) else {
            return XCTFail("expected an untrusted certificate")
        }
        XCTAssertEqual(fingerprint, seen)
        XCTAssertFalse(changed)
    }

    func testRefusedCertificateWithOtherPinChanged() {
        guard case .untrustedCertificate(_, let changed)? =
                ProxmoxClient.certificateProblem(rejected: true, fingerprint: seen, pinned: other) else {
            return XCTFail("expected an untrusted certificate")
        }
        XCTAssertTrue(changed)
    }

    /// App Transport Security drops the connection after the pinned certificate was accepted; that
    /// once showed up as "certificate changed" with the very fingerprint that was pinned.
    func testFailureAfterAcceptedCertificateIsNotACertificateProblem() {
        XCTAssertNil(ProxmoxClient.certificateProblem(rejected: false, fingerprint: seen, pinned: seen))
        XCTAssertNil(ProxmoxClient.certificateProblem(rejected: false, fingerprint: seen, pinned: nil))
    }

    func testNoHandshakeIsNotACertificateProblem() {
        XCTAssertNil(ProxmoxClient.certificateProblem(rejected: false, fingerprint: nil, pinned: seen))
    }
}
