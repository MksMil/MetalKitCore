import Metal

public struct PipelineKey: Hashable {
    public let vertexFunction: String
    public let fragmentFunction: String
    public let colorPixelFormat: MTLPixelFormat
    public let depthPixelFormat: MTLPixelFormat
    public let blendEnabled: Bool

    public init(
        vertexFunction: String,
        fragmentFunction: String,
        colorPixelFormat: MTLPixelFormat,
        depthPixelFormat: MTLPixelFormat = .invalid,
        blendEnabled: Bool = false
    ) {
        self.vertexFunction = vertexFunction
        self.fragmentFunction = fragmentFunction
        self.colorPixelFormat = colorPixelFormat
        self.depthPixelFormat = depthPixelFormat
        self.blendEnabled = blendEnabled
    }
}

public enum PipelineStateCacheError: Error {
    case functionNotFound(String)
}

public final class PipelineStateCache {
    private let graphicsDevice: GraphicsDevice
    private var cache: [PipelineKey: MTLRenderPipelineState] = [:]
    private let lock = NSLock()

    public init(graphicsDevice: GraphicsDevice) {
        self.graphicsDevice = graphicsDevice
    }

    public func pipelineState(for key: PipelineKey) throws -> MTLRenderPipelineState {
        lock.lock()
        if let cached = cache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        let state = try build(key)

        lock.lock()
        cache[key] = state
        lock.unlock()

        return state
    }

    public func pipelineStateAsync(for key: PipelineKey, completion: @escaping (Result<MTLRenderPipelineState, Error>) -> Void) {
        lock.lock()
        if let cached = cache[key] {
            lock.unlock()
            completion(.success(cached))
            return
        }
        lock.unlock()

        do {
            let descriptor = try makeDescriptor(key)
            graphicsDevice.device.makeRenderPipelineState(descriptor: descriptor) { [weak self] state, error in
                guard let self else { return }
                if let error {
                    completion(.failure(error))
                    return
                }
                guard let state else { return }
                self.lock.lock()
                self.cache[key] = state
                self.lock.unlock()
                completion(.success(state))
            }
        } catch {
            completion(.failure(error))
        }
    }

    private func build(_ key: PipelineKey) throws -> MTLRenderPipelineState {
        let descriptor = try makeDescriptor(key)
        return try graphicsDevice.device.makeRenderPipelineState(descriptor: descriptor)
    }

    private func makeDescriptor(_ key: PipelineKey) throws -> MTLRenderPipelineDescriptor {
        guard let vertexFn = graphicsDevice.library.makeFunction(name: key.vertexFunction) else {
            throw PipelineStateCacheError.functionNotFound(key.vertexFunction)
        }
        guard let fragmentFn = graphicsDevice.library.makeFunction(name: key.fragmentFunction) else {
            throw PipelineStateCacheError.functionNotFound(key.fragmentFunction)
        }

        let descriptor = MTLRenderPipelineDescriptor()
        descriptor.vertexFunction = vertexFn
        descriptor.fragmentFunction = fragmentFn
        descriptor.colorAttachments[0].pixelFormat = key.colorPixelFormat
        descriptor.depthAttachmentPixelFormat = key.depthPixelFormat

        if key.blendEnabled {
            let attachment = descriptor.colorAttachments[0]!
            attachment.isBlendingEnabled = true
            attachment.sourceRGBBlendFactor = .sourceAlpha
            attachment.destinationRGBBlendFactor = .oneMinusSourceAlpha
            attachment.sourceAlphaBlendFactor = .sourceAlpha
            attachment.destinationAlphaBlendFactor = .oneMinusSourceAlpha
        }

        return descriptor
    }
}
