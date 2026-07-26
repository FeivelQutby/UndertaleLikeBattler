//
//  ShopView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct ShopSheet: View {
    @ObservedObject var gameState: GameState
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color(red: 0.05, green: 0.05, blue: 0.05).ignoresSafeArea()
            
            VStack {
                Text("SHOP / CRAFT")
                    .font(.custom("PixelifySans-Bold", size: 20))
                    .foregroundColor(.white)
                    .padding(.top)
                
                // tampilin semua resource yang dimiliki
                HStack(spacing: 12) {
                    ForEach(ResourceType.allCases, id: \.self) { type in
                        VStack(spacing: 2) {
                            Text(type.rawValue.uppercased())
                                .font(.custom("PixelifySans-Regular", size: 9))
                                .foregroundColor(.gray)
                            Text("\(gameState.resources[type, default: 0])")
                                .font(.custom("PixelifySans-SemiBold", size: 13))
                                .foregroundColor(.yellow)
                        }
                    }
                }
                .padding(.bottom)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(gameState.availableItems) { item in
                            itemRow(item)
                        }
                    }
                    .padding()
                }
                
                Button {
                    dismiss()
                } label: {
                    Text("CLOSE")
                        .font(.custom("PixelifySans-SemiBold", size: 14))
                        .foregroundColor(.black)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.white)
                        .overlay(Rectangle().stroke(Color.yellow, lineWidth: 3))
                }
                .padding(.bottom)
            }
        }
    }
    
    func itemRow(_ item: Item) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name.uppercased())
                    .font(.custom("PixelifySans-SemiBold", size: 13))
                    .foregroundColor(.white)
                Text(item.description)
                    .font(.custom("PixelifySans-Regular", size: 10))
                    .foregroundColor(.gray)
                
                // tampilin cost per resource
                HStack(spacing: 8) {
                    ForEach(Array(item.cost.keys), id: \.self) { type in
                        Text("\(item.cost[type] ?? 0) \(type.rawValue)")
                            .font(.custom("PixelifySans-Regular", size: 10))
                            .foregroundColor(
                                gameState.resources[type, default: 0] >= (item.cost[type] ?? 0) ? .green : .red
                            )
                    }
                }
            }
            
            Spacer()
            
            if gameState.isOwned(item) {
                Text("OWNED")
                    .font(.custom("PixelifySans-SemiBold", size: 11))
                    .foregroundColor(.green)
            } else {
                Button {
                    _ = gameState.purchaseItem(item)
                } label: {
                    Text("CRAFT")
                        .font(.custom("PixelifySans-SemiBold", size: 12))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(gameState.canAfford(item) ? Color.yellow : Color.gray)
                }
                .disabled(!gameState.canAfford(item))
            }
        }
        .padding()
        .background(Color.white.opacity(0.08))
        .overlay(Rectangle().stroke(Color.white.opacity(0.2), lineWidth: 2))
    }
}

#Preview {
    ShopSheet(gameState: GameState())
}
