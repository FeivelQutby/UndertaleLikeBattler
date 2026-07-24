//
//  BattleView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import SwiftUI
import SpriteKit
import Combine

class BattleViewModel: ObservableObject, BattleSceneDelegate {
    @Published var hp: Int = 3
    @Published var isGameOver: Bool = false
    @Published var currentPhase: BattlePhase = .dodge
    @Published var shouldReturnToHub: Bool = false
    @Published var enemyHP: Int = 0
    @Published var enemyMaxHP: Int = 0
    
    var gameState: GameState?
    
    func didUpdateHP(_ hp: Int) {
        self.hp = hp
    }
    
    func didGameOver() {
        isGameOver = true
    }
    
    func didChangePhase(_ phase: BattlePhase) {
        self.currentPhase = phase
    }
    
    func didWinEncounter() {
        gameState?.addResources(10) 
        shouldReturnToHub = true
    }
    
    func didUpdateEnemyHP(_ hp: Int, maxHP: Int) {
        self.enemyHP = hp
        self.enemyMaxHP = maxHP
    }
}

struct BattleView: View {
    @ObservedObject var gameState: GameState
    @StateObject var viewModel = BattleViewModel()
    @State private var moveDirection: CGPoint = .zero
    @Environment(\.dismiss) private var dismiss
        
    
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
                    viewModel.gameState = gameState

                }
            
            VStack {
                HStack {
                    Text("HP: \(viewModel.hp)")
                        .font(.title2)
                        .foregroundColor(.white)
                        .padding()
                    Spacer()
                    Text(viewModel.currentPhase == .dodge ? "DODGE" : "ATTACK")
                        .font(.title2.bold())
                        .foregroundColor(viewModel.currentPhase == .dodge ? .yellow : .cyan)
                        .padding()
                }
                if viewModel.currentPhase == .attack {
                        VStack(spacing: 4) {
                            Text("ENEMY HP: \(viewModel.enemyHP)/\(viewModel.enemyMaxHP)")
                                .font(.caption.bold())
                                .foregroundColor(.white)
                            
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))
                                    Rectangle()
                                        .fill(Color.purple)
                                        .frame(width: geo.size.width * CGFloat(viewModel.enemyHP) / CGFloat(max(viewModel.enemyMaxHP, 1)))
                                }
                            }
                            .frame(height: 12)
                            .frame(maxWidth: 200)
                        }
                        .padding(.top, 4)
                    }
                Spacer()
                HStack {
                    VirtualJoystick(direction: $moveDirection)
                        .padding(30)
                    
                    Spacer()
                    
                    // attack button, cuma keliatan/aktif pas attack phase
                    if viewModel.currentPhase == .attack {
                        Button {
                            battleScene.shouldFireProjectile = true
                        } label: {
                            Text("ATTACK")
                                .font(.headline)
                                .foregroundColor(.black)
                                .padding()
                                .background(Circle().fill(Color.cyan))
                        }
                        .padding(.trailing, 20)
                    }
                }
            }
            
            if viewModel.isGameOver {
                Color.black.opacity(0.7).ignoresSafeArea()
                Text("GAME OVER")
                    .font(.largeTitle)
                    .foregroundColor(.white)
            }
        }
        .navigationBarBackButtonHidden(true)
        .onChange(of: moveDirection) { _, newValue in
            battleScene.moveDirection = newValue
        }
        .onChange(of: viewModel.shouldReturnToHub) { _, newValue in
            if newValue {
                dismiss()
            }
        }
        .onChange(of: viewModel.isGameOver) { _, newValue in
            if newValue {
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    dismiss()
                }
            }
        }
    }
}

#Preview {
    BattleView(gameState: GameState())

}
