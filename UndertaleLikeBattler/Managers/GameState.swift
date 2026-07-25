//
//  GameState.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 24/07/26.
//


import Foundation
import Combine

class GameState: ObservableObject {
    @Published var resources: Int = 0
    @Published var ownedItemIDs: Set<UUID> = []
    @Published var battleNumber: Int = 1 // BARU
    
    let availableItems: [Item] = [
        Item(name: "Iron Sword", cost: 20, description: "+20 melee range", effect: .increaseMeleeRange(20)),
        Item(name: "Vitality Charm", cost: 30, description: "+1 max HP", effect: .increaseMaxHP(1))
    ]
    
    func addResources(_ amount: Int) {
        resources += amount
    }
    
    func purchaseItem(_ item: Item) -> Bool {
        guard resources >= item.cost else { return false }
        guard !ownedItemIDs.contains(item.id) else { return false }
        
        resources -= item.cost
        ownedItemIDs.insert(item.id)
        return true
    }
    
    func advanceBattle() { // BARU
            battleNumber += 1
        }
    
    func isOwned(_ item: Item) -> Bool {
        ownedItemIDs.contains(item.id)
    }
    
    // BARU — hitung total bonus dari semua item yang dimiliki
    var totalMeleeRangeBonus: Int {
        ownedItems.reduce(0) { total, item in
            if case .increaseMeleeRange(let value) = item.effect {
                return total + value
            }
            return total
        }
    }
    
    var totalMaxHPBonus: Int {
        ownedItems.reduce(0) { total, item in
            if case .increaseMaxHP(let value) = item.effect {
                return total + value
            }
            return total
        }
    }
    
    var enemyHPForCurrentBattle: Int {
            return 8 + (battleNumber - 1) * 3 // battle 1 = 8, battle 2 = 11, battle 3 = 14, dst
        }
    
    private var ownedItems: [Item] {
        availableItems.filter { ownedItemIDs.contains($0.id) }
    }
}
