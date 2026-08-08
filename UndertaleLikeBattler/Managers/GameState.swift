//
//  GameState.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 24/07/26.
//


import Foundation
import Combine

class GameState: ObservableObject {
    @Published var resources: [ResourceType: Int] = [
        .bone: 10, .iron: 10, .essence: 10, .crystal: 10
    ]
    @Published var ownedItemIDs: Set<UUID> = []
    @Published var battleNumber: Int = 1
    
    let availableItems: [Item] = [
        Item(
            name: "Bone Dagger",
            cost: [.bone: 5],
            description: "+15 melee range",
            effect: .increaseMeleeRange(15)
        ),
        Item(
            name: "Iron Sword",
            cost: [.iron: 6, .bone: 2],
            description: "+25 melee range",
            effect: .increaseMeleeRange(25)
        ),
        Item(
            name: "Vitality Charm",
            cost: [.essence: 3],
            description: "+1 max HP",
            effect: .increaseMaxHP(1)
        ),
        Item(
            name: "Crystal Plate",
            cost: [.crystal: 2, .iron: 4],
            description: "+2 max HP",
            effect: .increaseMaxHP(2)
        )
    ]
    
    func addResources(_ drops: [ResourceType: Int]) {
        for (type, amount) in drops {
            resources[type, default: 0] += amount
        }
    }
    
    func advanceBattle() {
        battleNumber += 1
    }
    
    func canAfford(_ item: Item) -> Bool {
        for (type, amount) in item.cost {
            if resources[type, default: 0] < amount {
                return false
            }
        }
        return true
    }
    
    func purchaseItem(_ item: Item) -> Bool {
        guard canAfford(item) else { return false }
        guard !ownedItemIDs.contains(item.id) else { return false }
        
        for (type, amount) in item.cost {
            resources[type, default: 0] -= amount
        }
        ownedItemIDs.insert(item.id)
        return true
    }
    
    func isOwned(_ item: Item) -> Bool {
        ownedItemIDs.contains(item.id)
    }
    
    var totalMeleeRangeBonus: Int {
        ownedItems.reduce(0) { total, item in
            if case .increaseMeleeRange(let value) = item.effect { return total + value }
            return total
        }
    }
    
    var totalMaxHPBonus: Int {
        ownedItems.reduce(0) { total, item in
            if case .increaseMaxHP(let value) = item.effect { return total + value }
            return total
        }
    }
    
    private var ownedItems: [Item] {
        availableItems.filter { ownedItemIDs.contains($0.id) }
    }
}
