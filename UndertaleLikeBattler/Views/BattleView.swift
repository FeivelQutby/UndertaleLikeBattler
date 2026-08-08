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
        @Published var enemyName: String = ""
        @Published var showResultScreen: Bool = false // BARU
        @Published var lastDrops: [ResourceType: Int] = [:] // BARU
        @Published var enemySpriteName: String = ""
        @Published var enemyFrameCount: Int = 0
        @Published var isAttackOnCooldown: Bool = false
        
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
        
        func didWinEncounter(enemyDef: Enemy) {
            let drops = EnemyRoster.rollDrops(from: enemyDef)
            gameState?.addResources(drops)
            gameState?.advanceBattle()
            lastDrops = drops
            showResultScreen = true // munculin result screen dulu, BUKAN langsung shouldReturnToHub
        }
        
        func didUpdateEnemyHP(_ hp: Int, maxHP: Int) {
            self.enemyHP = hp
            self.enemyMaxHP = maxHP
        }
        
        func didUpdateEnemyName(_ name: String) {
            self.enemyName = name
        }
        
        func didStartEncounter(name: String, spriteName: String, frameCount: Int) {
            self.enemyName = name
            self.enemySpriteName = spriteName
            self.enemyFrameCount = frameCount
        }
        
        func didUpdateAttackCooldown(_ isOnCooldown: Bool) {
            self.isAttackOnCooldown = isOnCooldown
        }
    }

    struct BattleView: View {
        @ObservedObject var gameState: GameState
        @Binding var isPresented: Bool
        @StateObject var viewModel = BattleViewModel()
        @State private var moveDirection: CGPoint = .zero
        
        let battleScene: BattleScene
        
        init(gameState: GameState, isPresented: Binding<Bool>) {
            self.gameState = gameState
            self._isPresented = isPresented
            
            let scene = BattleScene()
            scene.size = CGSize(width: 400, height: 400)
            scene.scaleMode = .aspectFit
            scene.meleeRange = 60 + CGFloat(gameState.totalMeleeRangeBonus)
            scene.maxHP = 3 + gameState.totalMaxHPBonus
            scene.battleNumber = gameState.battleNumber
            self.battleScene = scene
            
            if let ironSword = gameState.availableItems.first(where: { $0.name == "Iron Sword" }) {
                scene.hasSwordEquipped = gameState.isOwned(ironSword)
            }
        }
        
        var body: some View {
            ZStack {
                SpriteView(scene: battleScene)
                    .ignoresSafeArea()
                    .onAppear {
                        battleScene.battleDelegate = viewModel
                        viewModel.gameState = gameState
                    }
                VStack {
                    HStack(alignment: .top) {
                        Text("HP: \(viewModel.hp)")
                            .font(.custom("PixelifySans-Bold", size: 18))
                            .foregroundColor(.red)
                            .padding()

                        Spacer()

                        VStack(spacing: 6) {
                            Text(viewModel.currentPhase == .dodge ? "DODGE" : "ATTACK")
                                .font(.custom("PixelifySans-Bold", size: 18))
                                .foregroundColor(viewModel.currentPhase == .dodge ? .yellow : .cyan)
                            
                            Text(viewModel.enemyName.uppercased())
                                .font(.custom("PixelifySans-Bold", size: 13))
                                .foregroundColor(.white)

                            Text("HP: \(viewModel.enemyHP)/\(viewModel.enemyMaxHP)")
                                .font(.custom("PixelifySans-SemiBold", size: 10))
                                .foregroundColor(.white)

                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.3))

                                    Rectangle()
                                        .fill(Color.purple)
                                        .frame(
                                            width: geo.size.width *
                                            CGFloat(viewModel.enemyHP) /
                                            CGFloat(max(viewModel.enemyMaxHP, 1))
                                        )
                                }
                                .overlay(Rectangle().stroke(Color.white, lineWidth: 2))
                            }
                            .frame(height: 10)
                            .frame(width: 90)

                            if viewModel.currentPhase == .dodge && !viewModel.enemySpriteName.isEmpty {
                                SpriteView(
                                    scene: EnemyPreviewScene(
                                        spriteName: viewModel.enemySpriteName,
                                        frameCount: viewModel.enemyFrameCount,
                                        size: CGSize(width: 90, height: 90)
                                    ),
                                    options: [.allowsTransparency]
                                )
                                .frame(width: 90, height: 90)
                            }
                        }
                        .padding()
                    }
                    
                    Spacer()
                    
                    HStack {
                        VirtualJoystick(direction: $moveDirection)
                            .padding(30)
                        
                        Spacer()
                        
                        VStack(spacing: 6) {
                            if viewModel.currentPhase == .attack {
                                Button {
                                    battleScene.shouldFireProjectile = true
                                } label: {
                                    Text("ATTACK")
                                        .font(.custom("PixelifySans-SemiBold", size: 12))
                                        .foregroundColor(.black)
                                        .padding()
                                        .background(Circle().fill(Color.cyan))
                                }
                                .disabled(viewModel.isAttackOnCooldown)
                            }
                        }
                        .padding(.trailing, 20)
                    }
                }
                
                if viewModel.isGameOver {
                    Color.black.opacity(0.8).ignoresSafeArea()
                    Text("GAME OVER")
                        .font(.custom("PixelifySans-Bold", size: 28))
                        .foregroundColor(.red)
                }
                
                if viewModel.showResultScreen {
                    Color.black.opacity(0.85).ignoresSafeArea()
                    
                    VStack(spacing: 20) {
                        Text("VICTORY")
                            .font(.custom("PixelifySans-Bold", size: 26))
                            .foregroundColor(.yellow)
                        
                        VStack(spacing: 8) {
                            Text("RESOURCES GAINED")
                                .font(.custom("PixelifySans-SemiBold", size: 12))
                                .foregroundColor(.white)
                            
                            if viewModel.lastDrops.isEmpty {
                                Text("Nothing this time...")
                                    .font(.custom("PixelifySans-Regular", size: 11))
                                    .foregroundColor(.gray)
                            } else {
                                ForEach(Array(viewModel.lastDrops.keys), id: \.self) { type in
                                    Text("+\(viewModel.lastDrops[type] ?? 0) \(type.rawValue)")
                                        .font(.custom("PixelifySans-Regular", size: 13))
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        Button {
                            isPresented = false // langsung balik ke Hub
                        } label: {
                            Text("CONTINUE")
                                .font(.custom("PixelifySans-SemiBold", size: 14))
                                .foregroundColor(.black)
                                .padding(.horizontal, 30)
                                .padding(.vertical, 10)
                                .background(Color.yellow)
                                .overlay(Rectangle().stroke(Color.white, lineWidth: 3))
                        }
                    }
                }
                
            }
            .onChange(of: moveDirection) { _, newValue in
                battleScene.moveDirection = newValue
            }
            .onChange(of: viewModel.shouldReturnToHub) { _, newValue in
                if newValue {
                    isPresented = false
                }
            }
            .onChange(of: viewModel.isGameOver) { _, newValue in
                if newValue {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        isPresented = false
                    }
                }
            }
        }
    }

    #Preview {
        BattleView(gameState: GameState(), isPresented: .constant(true))
    }
