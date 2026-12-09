import Foundation
import Testing
@testable import FabricTestSupport

@Suite("RAMDisk bounds and overflow safety")
struct RAMDiskSecurityTests {
    @Test("read and write near UInt64.max return out-of-range rather than trapping")
    func lbaOverflowDoesNotTrap() async {
        let disk = RAMDisk(blockSize: 512, capacityBlocks: 64)
        #expect(await disk.read(lba: UInt64.max, blocks: 1) == nil)
        #expect(await disk.read(lba: UInt64.max - 2, blocks: 8) == nil)
        #expect(await disk.write(lba: UInt64.max, data: Data(count: 512)) == false)
        #expect(await disk.write(lba: UInt64.max - 1, data: Data(count: 1024)) == false)
    }

    @Test("file-backed init rejects overflowing capacity without trapping")
    func fileBackedCapacityOverflowThrows() {
        let path = NSTemporaryDirectory() + "ramdisk-overflow-\(UUID().uuidString).img"
        defer { try? FileManager.default.removeItem(atPath: path) }
        #expect(throws: TargetDiskError.self) {
            _ = try RAMDisk(blockSize: 4096, capacityBlocks: UInt64.max, filePath: path)
        }
    }
}
