//
//  VirtualJoystick.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//


import SwiftUI

struct VirtualJoystick: View {
    // output: vector arah (-1...1 buat x dan y), dipakai buat gerakin player
    @Binding var direction: CGPoint
    
    var diameter: CGFloat = 100
    var knobDiameter: CGFloat = 45
    
    @State private var knobPosition: CGPoint = .zero
    
    var body: some View {
        ZStack {
            // base/track joystick
            Circle()
                .fill(Color.white.opacity(0.15))
                .overlay(
                    Circle().stroke(Color.white, lineWidth: 3)
                )
                .frame(width: diameter, height: diameter)
            
            // knob yang digeser
            Circle()
                .fill(Color.white.opacity(0.6))
                .overlay(
                    Circle().stroke(Color.white, lineWidth: 3)
                )
                .frame(width: knobDiameter, height: knobDiameter)
                .offset(x: knobPosition.x, y: knobPosition.y)
        }
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let maxRadius = diameter / 2
                    let dx = value.translation.width
                    let dy = value.translation.height
                    let distance = sqrt(dx * dx + dy * dy)
                    
                    if distance <= maxRadius {
                        knobPosition = CGPoint(x: dx, y: dy)
                    } else {
                        // batasi knob tetap di dalam radius base
                        let angle = atan2(dy, dx)
                        knobPosition = CGPoint(
                            x: cos(angle) * maxRadius,
                            y: sin(angle) * maxRadius
                        )
                    }
                    
                    // normalize jadi -1...1, ini yang dipakai buat gerakin player
                    direction = CGPoint(
                        x: knobPosition.x / maxRadius,
                        y: knobPosition.y / maxRadius
                    )
                }
                .onEnded { _ in
                    // balik ke tengah pas jari dilepas
                    knobPosition = .zero
                    direction = .zero
                }
        )
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        VirtualJoystick(direction: .constant(.zero))
    }
}
