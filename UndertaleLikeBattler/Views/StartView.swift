//
//  StartView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct StartView: View {
    @State private var navigateToHub = false
    @State private var battleID = UUID() // tambahin ini
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack(spacing: 40) {
                    Text("GAME TITLE")
                        .font(.system(size: 24, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    
                    Button {
                        battleID = UUID() // generate ID baru tiap kali Start ditekan
                        navigateToHub = true
                    } label: {
                        Text("START")
                            .font(.title2.bold())
                            .foregroundColor(.black)
                            .padding(.horizontal, 50)
                            .padding(.vertical, 16)
                            .background(Color.white)
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToHub) {
                HubView()
                    .id(battleID) // paksa identity baru tiap kali
            }
        }
    }
}

#Preview {
    StartView()
}
