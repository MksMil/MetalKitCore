import Metal
import MetalKit

/// Единая точка доступа к device/queue/library.
/// Прокидывается во все фабрики и рендер-пассы через DI, а не через синглтон,
/// чтобы облегчить тестирование и поддержку нескольких GPU (macOS eGPU-кейс).
public final class GraphicsDevice {
    public let device: MTLDevice
    public let commandQueue: MTLCommandQueue
    public let library: MTLLibrary

    public init?(preferredDevice: MTLDevice? = nil) {
        guard let device = preferredDevice ?? MTLCreateSystemDefaultDevice() else {
            return nil
        }
        guard let queue = device.makeCommandQueue() else {
            return nil
        }
        // Bundle.module — это ресурсный бандл САМОГО пакета, а не host-приложения.
        // Именно сюда SPM кладёт скомпилированный default.metallib из Shaders/*.metal.
        guard let library = try? device.makeDefaultLibrary(bundle: .module) else {
            return nil
        }

        self.device = device
        self.commandQueue = queue
        self.library = library
        queue.label = "metalkitcore.command-queue"
    }

    public func makeCommandBuffer(label: String) -> MTLCommandBuffer? {
        let buffer = commandQueue.makeCommandBuffer()
        buffer?.label = label
        return buffer
    }
}
