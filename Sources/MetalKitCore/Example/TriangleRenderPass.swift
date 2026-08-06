import Metal
import simd

public struct ColoredVertex {
    public var position: SIMD2<Float>
    public var color: SIMD3<Float>

    public init(position: SIMD2<Float>, color: SIMD3<Float>) {
        self.position = position
        self.color = color
    }
}

/// Референсная реализация RenderPass, поставляется вместе с библиотекой
/// как "hello world" / smoke-test пример, а не как production-код.
/// Пользователи библиотеки пишут свои проходы по этому образцу.
public final class TriangleRenderPass: RenderPass {
    public let name = "TrianglePass"

    private let pipelineCache: PipelineStateCache
    private let vertexBuffer: MTLBuffer
    private let colorPixelFormat: MTLPixelFormat

    public init(graphicsDevice: GraphicsDevice, pipelineCache: PipelineStateCache, colorPixelFormat: MTLPixelFormat) {
        self.pipelineCache = pipelineCache
        self.colorPixelFormat = colorPixelFormat

        let vertices: [ColoredVertex] = [
            ColoredVertex(position: [ 0.0,  0.6], color: [1, 0.3, 0.3]),
            ColoredVertex(position: [-0.6, -0.6], color: [0.3, 1, 0.3]),
            ColoredVertex(position: [ 0.6, -0.6], color: [0.3, 0.3, 1]),
        ]

        guard let buffer = graphicsDevice.device.makeBuffer(
            bytes: vertices,
            length: MemoryLayout<ColoredVertex>.stride * vertices.count,
            options: .storageModeShared
        ) else {
            fatalError("Failed to allocate vertex buffer")
        }
        self.vertexBuffer = buffer
    }

    public func makePassDescriptor(context: FrameContext) -> MTLRenderPassDescriptor? {
        RenderPassBuilder.makeColorPass(colorTexture: context.drawableTexture)
    }

    public func execute(encoder: MTLRenderCommandEncoder, context: FrameContext) {
        let key = PipelineKey(
            vertexFunction: "triangle_vertex",
            fragmentFunction: "triangle_fragment",
            colorPixelFormat: colorPixelFormat,
            depthPixelFormat: .invalid,
            blendEnabled: false
        )

        guard let pipelineState = try? pipelineCache.pipelineState(for: key) else {
            return
        }

        encoder.setRenderPipelineState(pipelineState)
        encoder.setVertexBuffer(vertexBuffer, offset: 0, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
    }
}
