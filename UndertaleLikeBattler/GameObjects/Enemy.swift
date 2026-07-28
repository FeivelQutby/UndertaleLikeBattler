//
//  Enemy.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import Foundation

struct Enemy {
    let name: String
    let maxHP: Int
    let allowedPatterns: [DodgePattern]
    let spawnIntervalMultiplier: Double // <1.0 = lebih cepat/susah, >1.0 = lebih lambat/gampang
    let color: String // buat nanti dipakai sprite/tint, sementara placeholder
    let dropTable: [DropEntry]
    let spriteName: String // BARU — nama asset di Assets.xcassets
    let frameCount: Int // BARU — jumlah frame di sprite sheet
}

struct EnemyRoster {
    static let enemies: [Enemy] = [
        Enemy(
            name: "Skeleton",
            maxHP: 6,
            allowedPatterns: [.fallingColumn, .verticalRain],
            spawnIntervalMultiplier: 1.3,
            color: "white",
            dropTable: [
                DropEntry(resource: .bone, chance: 0.9, minAmount: 2, maxAmount: 4),
                DropEntry(resource: .iron, chance: 0.2, minAmount: 1, maxAmount: 2)
            ],
            spriteName: "SkeletonIdle", // sesuaikan nama asset yang lo import
            frameCount: 4
        ),
        Enemy(
            name: "Orc",
            maxHP: 10,
            allowedPatterns: [.fallingColumn, .verticalRain, .sweepWave, .wallGap],
            spawnIntervalMultiplier: 1.0,
            color: "green",
            dropTable: [
                DropEntry(resource: .iron, chance: 0.7, minAmount: 2, maxAmount: 5),
                DropEntry(resource: .bone, chance: 0.3, minAmount: 1, maxAmount: 2),
                DropEntry(resource: .essence, chance: 0.15, minAmount: 1, maxAmount: 1)
            ],
            spriteName: "OrcIdle",
            frameCount: 4
        ),
        Enemy(
            name: "Dark Mage",
            maxHP: 14,
            allowedPatterns: [.diagonalCross, .telegraphedStrike, .curvedProjectile],
            spawnIntervalMultiplier: 0.85,
            color: "purple",
            dropTable: [
                DropEntry(resource: .essence, chance: 0.8, minAmount: 2, maxAmount: 4),
                DropEntry(resource: .crystal, chance: 0.25, minAmount: 1, maxAmount: 1)
            ],
            spriteName: "MageIdle",
            frameCount: 4
        ),
        Enemy(
            name: "Guardian",
            maxHP: 20,
            allowedPatterns: [.radialBurst, .shrinkingZone, .comboRainAndColumn],
            spawnIntervalMultiplier: 0.7,
            color: "orange",
            dropTable: [
                DropEntry(resource: .crystal, chance: 0.6, minAmount: 2, maxAmount: 3),
                DropEntry(resource: .iron, chance: 0.5, minAmount: 3, maxAmount: 5),
                DropEntry(resource: .essence, chance: 0.3, minAmount: 1, maxAmount: 3)
            ],
            spriteName: "", // belum ada asset, kosongin dulu
            frameCount: 0
        )
    ]
    
    static func enemyFor(battleNumber: Int) -> (enemy: Enemy, hpMultiplier: Double) {
        let index = (battleNumber - 1) % enemies.count
        let loopCount = (battleNumber - 1) / enemies.count
        let hpMultiplier = 1.0 + (Double(loopCount) * 0.5)
        return (enemies[index], hpMultiplier)
    }
    
    static func rollDrops(from enemy: Enemy) -> [ResourceType: Int] {
        var results: [ResourceType: Int] = [:]
        
        for entry in enemy.dropTable {
            let roll = Double.random(in: 0...1)
            if roll <= entry.chance {
                let amount = Int.random(in: entry.minAmount...entry.maxAmount)
                results[entry.resource, default: 0] += amount
            }
        }
        
        return results
    }
}
