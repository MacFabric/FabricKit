#if canImport(Network)
import Foundation
import Testing
@testable import FabricKit

@Suite("Security regressions (FabricKit)")
struct SecurityRegressionTests {
    @Test("port 0 is refused rather than silently rewritten to port 3260")
    func portZeroIsRefused() async throws {
        await #expect(throws: TransportError.self) {
            _ = try await NetworkTransport.connect(host: "127.0.0.1", port: 0, timeout: .seconds(1))
        }
    }
}
#endif
