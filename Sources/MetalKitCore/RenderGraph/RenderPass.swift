import Metal
import simd

public struct FrameContext {
    public let drawableTexture: MTLTexture
    public let depthTexture: MTLTexture?
    public let viewportSize: SIMD2<Float>
    public let deltaTime: Float
    public let frameIndex: Int

    public init(
        drawableTexture: MTLTexture,
        depthTexture: MTLTexture?,
        viewportSize: SIMD2<Float>,
        deltaTime: Float,
        frameIndex: Int
    ) {
        self.drawableTexture = drawableTexture
        self.depthTexture = depthTexture
        self.viewportSize = viewportSize
        self.deltaTime = deltaTime
        self.frameIndex = frameIndex
    }
}

public protocol RenderPass: AnyObject {
    var name: String { get }
    func makePassDescriptor(context: FrameContext) -> MTLRenderPassDescriptor?
    func execute(encoder: MTLRenderCommandEncoder, context: FrameContext)
}
