# MetalKitCore

Swift Package с базовыми паттернами для Metal-рендерера: pipeline state cache,
render pass builder, generic buffer, простой render graph.

## Установка

**Xcode:** File → Add Package Dependencies → вставить URL git-репозитория https://github.com/MksMil/MetalKitCore

**Package.swift:**
```swift
dependencies: [
    .package(url: "https://github.com/MksMil/MetalKitCore.git", from: "1.0.0")
]
```

## Использование

```swift
import SwiftUI
import MetalKitCore
// var renderer = Renderer(), in viewModel or another controller
struct ContentView: View {
  @StateObject var vm = ViewModel()
    var body: some View {
        MetalCanvas(renderer: vm.renderer)
            .ignoresSafeArea()
    }
}
```

Свой проход:
```swift
final class MyPass: RenderPass {
    let name = "MyPass"
    func makePassDescriptor(context: FrameContext) -> MTLRenderPassDescriptor? {
        RenderPassBuilder.makeColorPass(colorTexture: context.drawableTexture)
    }
    func execute(encoder: MTLRenderCommandEncoder, context: FrameContext) {
        // ...
    }
}

// in Renderer:
renderer.addPass(MyPass())
```

