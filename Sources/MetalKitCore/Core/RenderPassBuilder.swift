import Metal

public enum RenderPassBuilder {

    public static func makeColorPass(
        colorTexture: MTLTexture,
        clearColor: MTLClearColor = MTLClearColor(red: 0.05, green: 0.05, blue: 0.07, alpha: 1),
        loadAction: MTLLoadAction = .clear,
        storeAction: MTLStoreAction = .store
    ) -> MTLRenderPassDescriptor {
        let pass = MTLRenderPassDescriptor()
        pass.colorAttachments[0].texture = colorTexture
        pass.colorAttachments[0].loadAction = loadAction
        pass.colorAttachments[0].storeAction = storeAction
        pass.colorAttachments[0].clearColor = clearColor
        return pass
    }

    public static func addDepth(
        _ pass: MTLRenderPassDescriptor,
        depthTexture: MTLTexture,
        clearDepth: Double = 1.0,
        storeAction: MTLStoreAction = .dontCare
    ) -> MTLRenderPassDescriptor {
        pass.depthAttachment.texture = depthTexture
        pass.depthAttachment.loadAction = .clear
        pass.depthAttachment.storeAction = storeAction
        pass.depthAttachment.clearDepth = clearDepth
        return pass
    }

    public static func makeTransientTexture(
        device: MTLDevice,
        width: Int,
        height: Int,
        pixelFormat: MTLPixelFormat,
        usage: MTLTextureUsage = [.renderTarget, .shaderRead]
    ) -> MTLTexture? {
        let descriptor = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: pixelFormat,
            width: width,
            height: height,
            mipmapped: false
        )
        descriptor.usage = usage
        descriptor.storageMode = .private
        return device.makeTexture(descriptor: descriptor)
    }
}
