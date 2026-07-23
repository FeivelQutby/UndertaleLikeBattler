//
//  BattleScene.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import SpriteKit

class BattleScene: SKScene {
    var player: SKShapeNode!
    
    // dipanggil sekali pas scene pertama kali muncul
    override func didMove(to view: SKView) {
        backgroundColor = .black
        
        let border = SKShapeNode(rectOf: size)
        border.strokeColor = .white
        border.lineWidth = 3
        addChild(border)
        
        player = SKShapeNode(circleOfRadius: 10)
        player.fillColor = .red
        player.position = CGPoint(x: 0, y: 0)
        addChild(player)
        
        let spawnAction = SKAction.run { [weak self] in self?.spawnProjectile() }
        let wait = SKAction.wait(forDuration: 1.0)
        run(SKAction.repeatForever(SKAction.sequence([spawnAction, wait])))
    }
    
    // dipanggil terus tiap ada sentuhan/geseran jari
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        
        let maxX = size.width / 2 - 10
        let maxY = size.height / 2 - 10
        player.position = CGPoint(
            x: max(-maxX, min(maxX, location.x)),
            y: max(-maxY, min(maxY, location.y))
        )
    }
    
    // dipanggil OTOMATIS SETIAP FRAME (biasanya 60x per detik)
    override func update(_ currentTime: TimeInterval) {
        enumerateChildNodes(withName: "projectile") { node, _ in
            let distance = node.position.distance(to: self.player.position)
            if distance < 18 {
                print("KENA! Game Over")
                node.removeFromParent()
            }
        }
    }
    
    // function biasa, dipanggil manual dari didMove lewat SKAction
    func spawnProjectile() {
        let projectile = SKShapeNode(circleOfRadius: 8)
        projectile.fillColor = .yellow
        projectile.name = "projectile"
        projectile.position = CGPoint(x: CGFloat.random(in: -150...150), y: size.height / 2)
        addChild(projectile)
        
        let moveDown = SKAction.moveTo(y: -size.height / 2, duration: 2.0)
        let remove = SKAction.removeFromParent()
        projectile.run(SKAction.sequence([moveDown, remove]))
    }
}

extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        return sqrt(pow(point.x - x, 2) + pow(point.y - y, 2))
    }
}
