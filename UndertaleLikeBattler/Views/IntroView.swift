//
//  IntroView.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 08/08/26.
//

import SwiftUI

struct IntroPanel {
    let speaker: String? // nil kalau narasi biasa, ada isi kalau dialog karakter
    let text: String
    let imageAsset: String? // nil kalau nggak ada gambar (misal panel boss)
    let isDramatic: Bool // true buat styling beda (misal panel boss)
}

struct IntroView: View {
    @State private var currentPanel = 0
    @State private var showHub = false
    
    let panels: [IntroPanel] = [
        IntroPanel(speaker: nil, text: "Kamu terbangun sendirian di reruntuhan bawah tanah, tanpa ingatan bagaimana kamu sampai di sini.", imageAsset: "SkeletonIdle", isDramatic: false),
        IntroPanel(speaker: nil, text: "Untuk keluar, kamu harus jadi kuat. Kalahkan apa yang menghadang, kumpulkan material yang mereka tinggalkan.", imageAsset: "PlayerIdle", isDramatic: false),
        IntroPanel(speaker: nil, text: "Rakit senjata. Perkuat dirimu. Setiap langkah membawamu lebih dalam.", imageAsset: "iron_sword", isDramatic: false),
        IntroPanel(speaker: "???", text: "Begitu banyak yang mencoba keluar dari sini. Tak satupun berhasil.", imageAsset: nil, isDramatic: true),
        IntroPanel(speaker: "???", text: "Buktikan dirimu pantas, atau bergabunglah dengan yang lain di kegelapan ini.", imageAsset: nil, isDramatic: true)
    ]
    
    var body: some View {
        ZStack {
            if showHub {
                HubView()
                    .transition(.opacity)
            } else {
                introContent
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: showHub)
    }
    
    var introContent: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            let panel = panels[currentPanel]
            
            VStack(spacing: 30) {
                Spacer()
                
                if let imageAsset = panel.imageAsset {
                    Image(imageAsset)
                        .resizable()
                        .interpolation(.none) // biar tetep tajam, nggak blur (pixel art)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 100, height: 100)
                }
                
                VStack(spacing: 12) {
                    if let speaker = panel.speaker {
                        Text(speaker)
                            .font(.custom("PixelifySans-Bold", size: 16))
                            .foregroundColor(.red)
                    }
                    
                    Text(panel.text)
                        .font(.custom("PixelifySans-Regular", size: 14))
                        .foregroundColor(panel.isDramatic ? .red.opacity(0.9) : .white)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                
                Spacer()
                
                Button {
                    if currentPanel < panels.count - 1 {
                        currentPanel += 1
                    } else {
                        showHub = true
                    }
                } label: {
                    Text(currentPanel < panels.count - 1 ? "NEXT" : "BEGIN")
                        .font(.custom("PixelifySans-SemiBold", size: 14))
                        .foregroundColor(.black)
                        .padding(.horizontal, 30)
                        .padding(.vertical, 10)
                        .background(Color.yellow)
                        .overlay(Rectangle().stroke(Color.white, lineWidth: 3))
                }
                .padding(.bottom, 40)
            }
            
            // skip button, pojok kanan atas
            VStack {
                HStack {
                    Spacer()
                    Button {
                        showHub = true
                    } label: {
                        Text("SKIP")
                            .font(.custom("PixelifySans-Regular", size: 11))
                            .foregroundColor(.gray)
                            .padding()
                    }
                }
                Spacer()
            }
        }
    }
}

#Preview {
    IntroView()
}
