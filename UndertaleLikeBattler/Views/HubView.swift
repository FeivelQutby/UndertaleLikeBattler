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
    
    var body: some View {
        ZStack {
            Image("bg")
                    .resizable()
                    .ignoresSafeArea()
            
            VStack {
                // top bar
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
                        .overlay(Rectangle().stroke(Color.white.opacity(0.3), lineWidth: 2))                }
                .padding()
                
                Spacer()
                
                // placeholder sprite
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
                
                // bottom bar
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
                        navigateToBattle = true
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
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $navigateToBattle) {
            BattleView(gameState: gameState)
                .id(battleID)
        }
        .sheet(isPresented: $showShop) {
            ShopSheet(gameState: gameState)
        }
    }
}

#Preview {
    NavigationStack {
        HubView()
    }
}
