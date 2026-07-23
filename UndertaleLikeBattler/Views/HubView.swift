//
//  HubView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct HubView: View {
    @State private var navigateToBattle = false
    @State private var battleID = UUID()
    @State private var showShop = false
    
    // dummy data dulu, nanti diganti pakai GameState beneran
    @State private var resources: Int = 0
    @State private var progress: String = "Battle 1"
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                // top bar: Resources & Progress
                HStack {
                    Text("Resources: \(resources)")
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
                
                // placeholder sprite (nanti diganti asset player)
                Rectangle()
                    .fill(Color.gray)
                    .frame(width: 120, height: 160)
                    .overlay(
                        Text("Sprite")
                            .foregroundColor(.black)
                    )
                
                Spacer()
                
                // bottom bar: Shop & Battle button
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
            BattleView()
                .id(battleID)
        }
        .sheet(isPresented: $showShop) {
            ShopSheet()
        }
    }
}

#Preview {
    NavigationStack {
        HubView()
    }
}
