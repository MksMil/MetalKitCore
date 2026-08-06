import Metal

public final class BufferPool {
    private var freeList: [MTLBuffer] = []
    private let device: MTLDevice
    private let bufferSize: Int
    private let options: MTLResourceOptions
    private let lock = NSLock()

    public init(device: MTLDevice, bufferSize: Int, options: MTLResourceOptions = .storageModeShared) {
        self.device = device
        self.bufferSize = bufferSize
        self.options = options
    }

    public func dequeue() -> MTLBuffer {
        lock.lock()
        defer { lock.unlock() }

        if let buffer = freeList.popLast() {
            return buffer
        }
        return device.makeBuffer(length: bufferSize, options: options)!
    }

    public func enqueue(_ buffer: MTLBuffer) {
        lock.lock()
        freeList.append(buffer)
        lock.unlock()
    }
}

public final class FrameSemaphore {
    private let semaphore: DispatchSemaphore

    public init(maxInFlight: Int = 3) {
        semaphore = DispatchSemaphore(value: maxInFlight)
    }

    public func wait() {
        semaphore.wait()
    }

    public func signalOnCompletion(of commandBuffer: MTLCommandBuffer) {
        commandBuffer.addCompletedHandler { [weak self] _ in
            self?.semaphore.signal()
        }
    }
}
