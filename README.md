# MetalKitCore

Swift Package с базовыми паттернами для Metal-рендерера: pipeline state cache,
render pass builder, buffer pool, простой render graph.

## Установка

**Xcode:** File → Add Package Dependencies → вставить URL git-репозитория
после публикации (см. ниже).

**Package.swift:**
```swift
dependencies: [
    .package(url: "https://github.com/<you>/MetalKitCore.git", from: "1.0.0")
]
```

## Использование

```swift
import SwiftUI
import MetalKitCore

struct ContentView: View {
    var body: some View {
        MetalCanvas()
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

// где-то рядом с MTKView:
renderer.addPass(MyPass())
```

## Как довести до публикации

1. **Инициализировать git и запушить на GitHub:**
   ```bash
   cd MetalKitCore
   git init
   git add .
   git commit -m "Initial release"
   git branch -M main
   git remote add origin https://github.com/<you>/MetalKitCore.git
   git push -u origin main
   ```

2. **Проверить сборку локально** (нужен macOS + Xcode, в этой песочнице нет Metal/macOS SDK):
   ```bash
   swift build
   swift test
   ```

3. **Semantic versioning через git tags:**
   ```bash
   git tag 1.0.0
   git push origin 1.0.0
   ```
   SPM резолвит зависимости по тегам — без тега `from: "1.0.0"` в Package.swift
   потребителя работать не будет.

4. **CI (GitHub Actions)** — гоняет `swift build`/`swift test` на macOS-раннере
   при каждом PR. Пример workflow — `.github/workflows/swift.yml` (добавь при желании,
   раннер обязательно `macos-latest`, Linux-раннер не умеет в Metal).

5. **Документация через DocC** (опционально, когда API стабилизируется):
   ```bash
   swift package generate-documentation
   ```
   Даёт красивую документацию, публикуемую на GitHub Pages, с автогенерацией
   из doc-комментариев (`///`) над public API.

6. **Дальнейшее версионирование:**
   - `1.0.x` — patch, багфиксы, без изменения API
   - `1.x.0` — minor, новый public API, обратная совместимость сохранена
   - `x.0.0` — major, breaking changes (например, смена сигнатуры `RenderPass`)

## Известные ограничения скелета

- `TriangleRenderPass` — демонстрационный пример, не предназначен для продакшена,
  можно отключить через `MetalCanvas(includeExampleTrianglePass: false)`.
- Render graph линейный, без авто-резолва зависимостей между проходами —
  осознанное упрощение, см. секцию "Как расширять" в исходном README скелета.
- Требует iOS 15+ / macOS 12+ (можно понизить в `Package.swift`, если нужен
  более широкий охват устройств — но тогда часть Metal API может быть недоступна).
