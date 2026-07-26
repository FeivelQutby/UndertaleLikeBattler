//
//  HubView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct HubView: View {
    @StateObject var gameState = GameState()
    @State private var showBattle = false
    @State private var battleID = UUID()
    @State private var showShop = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if showBattle {
                BattleView(gameState: gameState, isPresented: $showBattle)
                    .id(battleID)
                    .transition(.opacity)
            } else {
                hubContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showBattle)
        .sheet(isPresented: $showShop) {
            ShopSheet(gameState: gameState)
        }
    }
    
    var hubContent: some View {
        ZStack {
            Image("hub")
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    HStack(spacing: 8) {
                        ForEach(ResourceType.allCases, id: \.self) { type in
                            VStack(spacing: 2) {
                                Text(type.rawValue.prefix(1)) // inisial doang, biar ringkas: B, I, E, C
                                    .font(.custom("PixelifySans-Regular", size: 8))
                                    .foregroundColor(.gray)
                                Text("\(gameState.resources[type, default: 0])")
                                    .font(.custom("PixelifySans-SemiBold", size: 12))
                                    .foregroundColor(.yellow)
                            }
                        }
                    }
                    .padding(10)
                    .background(Color.white.opacity(0.1))
                    .overlay(Rectangle().stroke(Color.white.opacity(0.3), lineWidth: 2))
                    Spacer()
                    
                    Text("BATTLE \(gameState.battleNumber)")
                        .font(.custom("PixelifySans-SemiBold", size: 12))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.white.opacity(0.1))
                        .overlay(Rectangle().stroke(Color.white.opacity(0.3), lineWidth: 2))
                }
                .padding()
                
                Spacer()
                
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 120, height: 160)
                    .overlay(Rectangle().stroke(Color.white, lineWidth: 3))
                    .overlay(
                        Text("SPRITE")
                            .font(.custom("PixelifySans-Regular", size: 12))
                            .foregroundColor(.white)
                    )
                    .offset(x:-100, y: 50)
                
                Spacer()
                
                HStack {
                    Button {
                        showShop = true
                    } label: {
                        Text("SHOP")
                            .font(.custom("PixelifySans-SemiBold", size: 14))
                            .foregroundColor(.black)
                            .padding()
                            .background(Color.white)
                            .overlay(Rectangle().stroke(Color.yellow, lineWidth: 3))
                    }
                    
                    Spacer()
                    
                    Button {
                        battleID = UUID()
                        showBattle = true
                    } label: {
                        Text("BATTLE")
                            .font(.custom("PixelifySans-SemiBold", size: 14))
                            .foregroundColor(.black)
                            .padding()
                            .background(Color.yellow)
                            .overlay(Rectangle().stroke(Color.white, lineWidth: 3))
                    }
                }
                .padding()
            }
        }
    }
}

#Preview {
    HubView()
}
