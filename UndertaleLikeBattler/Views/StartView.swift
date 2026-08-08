//
//  StartView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import SwiftUI

struct StartView: View {
    @State private var showHub = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            if showHub {
                IntroView()
                    .transition(.opacity)
            } else {
                startContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.6), value: showHub)
    }
    
    var startContent: some View {
        ZStack {
            Image("start")
                .resizable()
                .ignoresSafeArea()
            
            VStack(spacing: 50) {
                Text("BOXBOUND")
                    .font(.custom("PixelifySans-Bold", size: 32))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                Button {
                    showHub = true
                } label: {
                    Text("START")
                        .font(.custom("PixelifySans-SemiBold", size: 18))
                        .foregroundColor(.black)
                        .padding(.horizontal, 40)
                        .padding(.vertical, 16)
                        .background(Color.yellow)
                        .overlay(Rectangle().stroke(Color.white, lineWidth: 3))
                }
            }
        }
    }
}

#Preview {
    StartView()
}
