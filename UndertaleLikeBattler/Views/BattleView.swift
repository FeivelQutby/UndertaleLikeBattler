//
//  BattleView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

// BattleView.swift
import SwiftUI
import SpriteKit

struct BattleView: View {
    var scene: SKScene {
        let scene = BattleScene()
        scene.size = CGSize(width: 400, height: 400) // ukuran box arena
        scene.scaleMode = .aspectFit
        return scene
    }
    
    var body: some View {
        SpriteView(scene: scene)
            .ignoresSafeArea()
    }
}
