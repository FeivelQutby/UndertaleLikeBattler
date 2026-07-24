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
    
    let availableItems: [Item] = [
            Item(name: "Iron Sword", cost: 20, description: "+20 melee range", effect: .increaseMeleeRange(20)),
            Item(name: "Vitality Charm", cost: 30, description: "+1 max HP", effect: .increaseMaxHP(1))
        ]
    
    func addResources(_ amount: Int) {
        resources += amount
    }
    
    func purchaseItem(_ item: Item) -> Bool {
            guard resources >= item.cost else { return false }
            guard !ownedItemIDs.contains(item.id) else { return false } // udah punya, nggak bisa beli lagi
            
            resources -= item.cost
            ownedItemIDs.insert(item.id)
            return true
        }
    
    func isOwned(_ item: Item) -> Bool {
            ownedItemIDs.contains(item.id)
        }
}
