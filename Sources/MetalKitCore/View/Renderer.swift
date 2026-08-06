import MetalKit

public final class Renderer: NSObject {
  public let graphicsDevice: GraphicsDevice
  public let pipelineCache: PipelineStateCache
  public let renderGraph: RenderGraph
  public let frameSemaphore: FrameSemaphore
  
  public var frameIndex: Int = 0
  public var lastFrameTime: CFTimeInterval = CACurrentMediaTime()
  
  public var mtkView: MTKView?
  
  public init?(mtkView: MTKView?) {
    
    guard let graphicsDevice = GraphicsDevice() else { return nil }
    self.graphicsDevice = graphicsDevice
    self.pipelineCache = PipelineStateCache(graphicsDevice: graphicsDevice)
    self.renderGraph = RenderGraph()
    self.frameSemaphore = FrameSemaphore(maxInFlight: 3)
    
    super.init()
    if let mtkView{
      assignMtkView(mtkView)
      //    mtkView.depthStencilPixelFormat = .invalid
    }
  }
  
  public func assignMtkView(_ mtkView: MTKView){
    self.mtkView = mtkView
    mtkView.device = graphicsDevice.device
    mtkView.delegate = self
    mtkView.colorPixelFormat = .bgra8Unorm
  }
  public func makeExample(){
    addPass(TriangleRenderPass(graphicsDevice: graphicsDevice,
                               pipelineCache: pipelineCache,
                               colorPixelFormat: .bgra8Unorm))
  }
  /// Публичный доступ к графу — пользователь библиотеки добавляет свои проходы отсюда.
  public func addPass(_ pass: RenderPass) {
    renderGraph.addPass(pass)
  }
}

// MARK: MTKViewDelegate
extension Renderer: MTKViewDelegate{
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
