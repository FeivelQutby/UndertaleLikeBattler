//
//  ShopView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct ShopSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack {
                Text("SHOP / CRAFT")
                    .font(.system(size: 20, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                    .padding()
                
                Spacer()
                
                Text("(item list nanti di sini)")
                    .foregroundColor(.gray)
                
                Spacer()
                
                Button("Close") {
                    dismiss()
                }
                .foregroundColor(.white)
                .padding()
            }
        }
    }
}

#Preview {
    ShopSheet()
}
