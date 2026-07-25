//
//  StartView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import SwiftUI

struct StartView: View {
    @State private var navigateToHub = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Image("bg")
                    .resizable()
                    .ignoresSafeArea()
                VStack(spacing: 50) {
                    Text("UNDERTALE LIKE BATTLER")
                        .font(.custom("PixelifySans-Bold", size: 32))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                    
                    Button {
                        navigateToHub = true
                    } label: {
                        Text("START")
                            .font(.custom("PixelifySans-SemiBold", size: 18))
                            .foregroundColor(.black)
                            .padding(.horizontal, 40)
                            .padding(.vertical, 16)
                            .background(Color.yellow)
                            .overlay(
                                Rectangle()
                                    .stroke(Color.white, lineWidth: 3)
                            )
                    }
                }
            }
            .navigationDestination(isPresented: $navigateToHub) {
                HubView()
            }
        }
    }
}

#Preview {
    StartView()
}
