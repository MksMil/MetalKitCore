import Metal

public final class RenderGraph {
    private var passes: [RenderPass] = []

    public init() {}

    public func addPass(_ pass: RenderPass) {
        passes.append(pass)
    }

    public func removeAllPasses() {
        passes.removeAll()
    }

    public func execute(commandBuffer: MTLCommandBuffer, context: FrameContext) {
        for pass in passes {
            guard let descriptor = pass.makePassDescriptor(context: context) else {
                continue
            }
            guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else {
                assertionFailure("Failed to create encoder for pass: \(pass.name)")
                continue
            }
            encoder.label = pass.name
            encoder.pushDebugGroup(pass.name)
            pass.execute(encoder: encoder, context: context)
            encoder.popDebugGroup()
            encoder.endEncoding()
        }
    }
}
