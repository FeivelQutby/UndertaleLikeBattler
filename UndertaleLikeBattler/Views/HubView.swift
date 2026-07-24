//
//  HubView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct HubView: View {
    @StateObject var gameState = GameState()
    @State private var navigateToBattle = false
    @State private var battleID = UUID()
    @State private var showShop = false
    
    var progress: String = "Battle 1" // masih dummy dulu, belum urgent
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                HStack {
                    Text("Resources: \(gameState.resources)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.white.opacity(0.15))
                    
                    Spacer()
                    
                    Text(progress)
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(10)
                        .background(Color.white.opacity(0.15))
                }
                .padding()
                
                Spacer()
                
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 120, height: 160)
                    .overlay(Text("Sprite").foregroundColor(.black))
                
                Spacer()
                
                HStack {
                    Button {
                        showShop = true
                    } label: {
                        Text("SHOP")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(.black)
                            .padding()
                            .background(Circle().fill(Color.white))
                    }
                    
                    Spacer()
                    
                    Button {
                        battleID = UUID()
                        navigateToBattle = true
                    } label: {
                        Text("BATTLE")
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundColor(.black)
                            .padding()
                            .background(Circle().fill(Color.white))
                    }
                }
                .padding()
            }
        }
        .navigationDestination(isPresented: $navigateToBattle) {
            BattleView(gameState: gameState) // kirim gameState yang sama ke Battle
                .id(battleID)
        }
        .sheet(isPresented: $showShop) {
            ShopSheet(gameState: gameState)        }
    }
}

#Preview {
    NavigationStack {
        HubView()
    }
}
