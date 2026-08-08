//
//  ResourceType.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 26/07/26.
//


import Foundation

enum ResourceType: String, CaseIterable {
    case bone = "Bone"
    case iron = "Iron"
    case essence = "Essence"
    case crystal = "Crystal"
}

struct DropEntry {
    let resource: ResourceType
    let chance: Double // 0.0 - 1.0
    let minAmount: Int
    let maxAmount: Int
}
