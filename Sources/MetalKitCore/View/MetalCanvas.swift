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
typealias ViewRepresentable = NSViewRepresentable
#elseif os(iOS)
typealias ViewRepresentable = UIViewRepresentable
#endif

struct MetalViewRepresentable: ViewRepresentable {
    @Binding var metalView: MTKView
    
#if os(macOS)
    func makeNSView(context: Context) -> some NSView {
        metalView
    }
    func updateNSView(_ uiView: NSViewType, context: Context) {
        updateMetalView()
    }
#elseif os(iOS)
    func makeUIView(context: Context) -> MTKView {
        metalView
    }
    
    func updateUIView(_ uiView: MTKView, context: Context) {
        updateMetalView()
    }
#endif
    
    func updateMetalView() {
    }
}
