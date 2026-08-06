import MetalKit

public final class Renderer: NSObject, MTKViewDelegate {
    private let graphicsDevice: GraphicsDevice
    private let pipelineCache: PipelineStateCache
    private let renderGraph: RenderGraph
    private let frameSemaphore: FrameSemaphore

    private var frameIndex: Int = 0
    private var lastFrameTime: CFTimeInterval = CACurrentMediaTime()

    /// includeExampleTrianglePass: по умолчанию true, чтобы "из коробки" что-то
    /// отрисовывалось. В реальном приложении ставь false и регистрируй свои
    /// проходы через `renderGraph`.
    public init?(mtkView: MTKView, includeExampleTrianglePass: Bool = true) {
        guard let graphicsDevice = GraphicsDevice() else { return nil }
        self.graphicsDevice = graphicsDevice
        self.pipelineCache = PipelineStateCache(graphicsDevice: graphicsDevice)
        self.renderGraph = RenderGraph()
        self.frameSemaphore = FrameSemaphore(maxInFlight: 3)

        super.init()

        mtkView.device = graphicsDevice.device
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.depthStencilPixelFormat = .invalid

        if includeExampleTrianglePass {
            let trianglePass = TriangleRenderPass(
                graphicsDevice: graphicsDevice,
                pipelineCache: pipelineCache,
                colorPixelFormat: mtkView.colorPixelFormat
            )
            renderGraph.addPass(trianglePass)
        }
    }

    /// Публичный доступ к графу — пользователь библиотеки добавляет свои проходы отсюда.
    public func addPass(_ pass: RenderPass) {
        renderGraph.addPass(pass)
    }

    public func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    public func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let commandBuffer = graphicsDevice.makeCommandBuffer(label: "frame.\(frameIndex)") else {
            return
        }

        frameSemaphore.wait()
        frameSemaphore.signalOnCompletion(of: commandBuffer)

        let now = CACurrentMediaTime()
        let deltaTime = Float(now - lastFrameTime)
        lastFrameTime = now

        let context = FrameContext(
            drawableTexture: drawable.texture,
            depthTexture: nil,
            viewportSize: SIMD2(Float(view.drawableSize.width), Float(view.drawableSize.height)),
            deltaTime: deltaTime,
            frameIndex: frameIndex
        )

        renderGraph.execute(commandBuffer: commandBuffer, context: context)

        commandBuffer.present(drawable)
        commandBuffer.commit()

        frameIndex += 1
    }
}
