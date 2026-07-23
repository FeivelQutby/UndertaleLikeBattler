//
//  BattleView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

// BattleView.swift
import SwiftUI
import SpriteKit
import Combine

class BattleViewModel: ObservableObject, BattleSceneDelegate {
    @Published var hp: Int = 3
    @Published var isGameOver: Bool = false
    
    func didUpdateHP(_ hp: Int) {
        self.hp = hp
    }
    
    func didGameOver() {
        isGameOver = true
    }
}

struct BattleView: View {
    @StateObject var viewModel = BattleViewModel()
    @State private var moveDirection: CGPoint = .zero
    
    let battleScene: BattleScene = {
        let scene = BattleScene()
        scene.size = CGSize(width: 400, height: 400)
        scene.scaleMode = .aspectFit
        return scene
    }()
    
    var body: some View {
        ZStack {
            SpriteView(scene: battleScene)
                .ignoresSafeArea()
                .onAppear {
                    battleScene.battleDelegate = viewModel
                }
            
            VStack {
                HStack {
                    Text("HP: \(viewModel.hp)")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                    Spacer()
                }
                Spacer()
                HStack {
                    VirtualJoystick(direction: $moveDirection)
                        .padding(30)
                    Spacer()
                }
            }
            
            if viewModel.isGameOver {
                Color.black.opacity(0.7)
                    .ignoresSafeArea()
                Text("GAME OVER")
                    .font(.largeTitle)
                    .foregroundColor(.white)
            }
        }
        .onChange(of: moveDirection) { _, newValue in
            battleScene.moveDirection = newValue
        }
    }
}

#Preview {
    BattleView()
}
