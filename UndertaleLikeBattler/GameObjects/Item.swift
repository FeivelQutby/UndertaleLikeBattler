//
//  Item.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 24/07/26.
//


import Foundation

struct Item: Identifiable {
    let id = UUID()
    let name: String
    let cost: [ResourceType: Int] 
    let description: String
    let effect: ItemEffect
}

enum ItemEffect {
    case increaseMaxHP(Int)
    case increaseMeleeRange(Int)
    // nanti bisa ditambah: unlockProjectile, increaseDamage, dll
}
