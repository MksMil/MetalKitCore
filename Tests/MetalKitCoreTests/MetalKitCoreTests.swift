import XCTest
@testable import MetalKitCore

final class MetalKitCoreTests: XCTestCase {

    func testPipelineKeyIsHashable() {
        let a = PipelineKey(vertexFunction: "v", fragmentFunction: "f", colorPixelFormat: .bgra8Unorm)
        let b = PipelineKey(vertexFunction: "v", fragmentFunction: "f", colorPixelFormat: .bgra8Unorm)
        XCTAssertEqual(a, b)

        var set = Set<PipelineKey>()
        set.insert(a)
        set.insert(b)
        XCTAssertEqual(set.count, 1)
    }

    func testGraphicsDeviceInitializesOnAvailableGPU() throws {
        // На CI-раннерах без GPU (Linux) MTLCreateSystemDefaultDevice вернёт nil —
        // тест просто скипается, а не падает.
        guard GraphicsDevice() != nil else {
            throw XCTSkip("No Metal device available in this environment")
        }
    }
}
