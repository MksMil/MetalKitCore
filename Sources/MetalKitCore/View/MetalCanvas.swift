import SwiftUI
import MetalKit

#if os(iOS)
import UIKit
public typealias PlatformViewRepresentable = UIViewRepresentable
#else
import AppKit
public typealias PlatformViewRepresentable = NSViewRepresentable
#endif

public struct MetalCanvas: PlatformViewRepresentable {

    public final class Coordinator {
        public var renderer: Renderer?
    }

    private let includeExampleTrianglePass: Bool

    public init(includeExampleTrianglePass: Bool = true) {
        self.includeExampleTrianglePass = includeExampleTrianglePass
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    private func makeConfiguredView(context: Context) -> MTKView {
        let view = MTKView()
        view.preferredFramesPerSecond = 60
        view.enableSetNeedsDisplay = false
        context.coordinator.renderer = Renderer(mtkView: view, includeExampleTrianglePass: includeExampleTrianglePass)
        view.delegate = context.coordinator.renderer
        return view
    }

    #if os(iOS)
    public func makeUIView(context: Context) -> MTKView {
        makeConfiguredView(context: context)
    }
    public func updateUIView(_ uiView: MTKView, context: Context) {}
    #else
    public func makeNSView(context: Context) -> MTKView {
        makeConfiguredView(context: context)
    }
    public func updateNSView(_ nsView: MTKView, context: Context) {}
    #endif
}
