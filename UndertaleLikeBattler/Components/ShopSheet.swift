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
            Color.black.ignoresSafeArea()
            
            VStack {
                Text("SHOP / CRAFT")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding()
                
                Text("Resources: \(gameState.resources)")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.yellow)
                
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(gameState.availableItems) { item in
                            itemRow(item)
                        }
                    }
                    .padding()
                }
                
                Button("Close") {
                    dismiss()
                }
                .foregroundColor(.white)
                .padding()
            }
        }
    }
    
    func itemRow(_ item: Item) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                Text(item.description)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            if gameState.isOwned(item) {
                Text("OWNED")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundColor(.green)
            } else {
                Button {
                    _ = gameState.purchaseItem(item)
                } label: {
                    Text("\(item.cost)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(gameState.resources >= item.cost ? Color.yellow : Color.gray)
                }
                .disabled(gameState.resources < item.cost)
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
    }
}

#Preview {
    ShopSheet(gameState: GameState())
}
