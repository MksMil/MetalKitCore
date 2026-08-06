import MetalKit

public struct MetalScalarBuffer<T> {
  public let mtlBuffer: MTLBuffer
  public let pointer: UnsafeMutablePointer<T>
  
 public init(mtlBufferOptions: MTLResourceOptions = [], mtlDevice: MTLDevice) {
    self.mtlBuffer = mtlDevice.makeBuffer(length: MemoryLayout<T>.stride,
                                          options: mtlBufferOptions)!
    self.pointer = mtlBuffer.contents().bindMemory(to: T.self, capacity: 1)
  }
  public var currentValue: T {
    pointer.pointee
  }
  
  public func setValue(_ handler: (inout T) -> Void ){
    handler(&pointer.pointee)
  }
  
  public func updateValue<V>(keyPath: WritableKeyPath<T,V>, value: V){
    setValue { uniform in
      uniform[keyPath: keyPath] = value
    }
  }
  
}
