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
            Image("bg")
                .resizable()
                .ignoresSafeArea()
            
            VStack {
                HStack {
                    Text("RESOURCES: \(gameState.resources)")
                        .font(.custom("PixelifySans-SemiBold", size: 12))
                        .foregroundColor(.yellow)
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
