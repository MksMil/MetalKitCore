import SwiftUI
import MetalKit

public struct MetalCanvas: View {
  @State private var metalView: MTKView
  @State private var renderer: Renderer?
  
  public init(metalView: MTKView = MTKView(), renderer: Renderer?) {
    self.metalView = metalView
    if let renderer{
      self.renderer = renderer
      renderer.assignMtkView(metalView)
    } else {
      self.renderer = Renderer(mtkView: metalView)
    }
  }
  
  public var body: some View {
    MetalViewRepresentable(metalView: $metalView)
  }
}

#if os(macOS)
public typealias ViewRepresentable = NSViewRepresentable
#elseif os(iOS)
public typealias ViewRepresentable = UIViewRepresentable
#endif

public struct MetalViewRepresentable: ViewRepresentable {
    @Binding public var metalView: MTKView
    
#if os(macOS)
  public func makeNSView(context: Context) -> some NSView {
        metalView
    }
  public func updateNSView(_ uiView: NSViewType, context: Context) {
        updateMetalView()
    }
#elseif os(iOS)
  public func makeUIView(context: Context) -> MTKView {
        metalView
    }
    
  public func updateUIView(_ uiView: MTKView, context: Context) {
        updateMetalView()
    }
#endif
    
  public func updateMetalView() {
    }
}
