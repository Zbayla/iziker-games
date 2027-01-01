import SpriteKit
import SwiftUI

@main
struct StackApp: App {
    @State private var scene = GameScene()

    var body: some Scene {
        WindowGroup {
            SpriteView(scene: scene, preferredFramesPerSecond: 120)
                .ignoresSafeArea()
                .statusBarHidden()
                .persistentSystemOverlays(.hidden)
        }
    }
}
