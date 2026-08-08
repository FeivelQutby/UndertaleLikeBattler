//
//  Enemy.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import Foundation
import CoreGraphics

enum EnemyMovementPattern: CaseIterable {
    case stationary      // diem aja (behavior lama)
    case circling         // muter mengelilingi titik tengah
    case pingPong          // bolak-balik kiri-kanan
    case fleeFromPlayer   // menjauh dari posisi player
    case randomTeleport   // pindah posisi acak tiap beberapa detik
}

struct Enemy {
    let name: String
    let maxHP: Int
    let allowedPatterns: [DodgePattern]
    let spawnIntervalMultiplier: Double
    let color: String
    let dropTable: [DropEntry]
    let idleSpriteName: String
    let idleFrameCount: Int
    let idleNativeSize: CGFloat // BARU
    let runSpriteName: String
    let runFrameCount: Int
    let runNativeSize: CGFloat // BARU
    let movementPattern: EnemyMovementPattern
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
            idleSpriteName: "SkeletonIdle",
            idleFrameCount: 4,
            idleNativeSize: 32,
            runSpriteName: "SkeletonRun",
            runFrameCount: 6,
            runNativeSize: 64,
            movementPattern: .pingPong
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
            idleSpriteName: "OrcIdle",
                idleFrameCount: 4,
                idleNativeSize: 32,
                runSpriteName: "OrcRun",
                runFrameCount: 6,
                runNativeSize: 64,
                movementPattern: .circling
            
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
            idleSpriteName: "MageIdle",
                idleFrameCount: 4,
                idleNativeSize: 32,
                runSpriteName: "MageRun",
                runFrameCount: 6,
                runNativeSize: 64,
                movementPattern: .fleeFromPlayer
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
            idleSpriteName: "PlayerIdle",
                idleFrameCount: 4,
                idleNativeSize: 32,
                runSpriteName: "PlayerRun",
                runFrameCount: 6,
                runNativeSize: 64,
                movementPattern: .randomTeleport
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
