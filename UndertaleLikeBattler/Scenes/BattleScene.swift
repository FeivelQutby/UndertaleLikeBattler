//
//  BattleScene.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import SpriteKit

// protocol buat scene "ngomong" ke SwiftUI (delegate pattern)
protocol BattleSceneDelegate: AnyObject {
    func didUpdateHP(_ hp: Int)
    func didGameOver()
}

class BattleScene: SKScene {
    var player: SKShapeNode!
    var hp: Int = 3 {
        didSet {
            battleDelegate?.didUpdateHP(hp)
            if hp <= 0 {
                battleDelegate?.didGameOver()
                isPaused = true
            }
        }
    }
    weak var battleDelegate: BattleSceneDelegate?
    
    override func didMove(to view: SKView) {
        backgroundColor = .black
        
        let border = SKShapeNode(rectOf: size)
        border.strokeColor = .white
        border.lineWidth = 3
        border.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(border)
        
        player = SKShapeNode(circleOfRadius: 15)
        player.fillColor = .red
        player.name = "player"
        player.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(player)
        
        let spawnAction = SKAction.run { [weak self] in self?.spawnProjectile() }
        let wait = SKAction.wait(forDuration: 1.0)
        run(SKAction.repeatForever(SKAction.sequence([spawnAction, wait])))
    }
    
    var moveDirection: CGPoint = .zero
    let moveSpeed: CGFloat = 200 // points per second

    override func update(_ currentTime: TimeInterval) {
        // movement berdasarkan joystick, dijalanin tiap frame
        let dx = moveDirection.x * moveSpeed * (1.0/60.0) // asumsi 60 fps
        let dy = -moveDirection.y * moveSpeed * (1.0/60.0) // dy dibalik karena SwiftUI vs SpriteKit y-axis kebalik
        
        let radius: CGFloat = 15
        let newX = max(radius, min(size.width - radius, player.position.x + dx))
        let newY = max(radius, min(size.height - radius, player.position.y + dy))
        player.position = CGPoint(x: newX, y: newY)
        
        // collision check (dari kode sebelumnya)
        enumerateChildNodes(withName: "projectile") { node, _ in
            let distance = node.position.distance(to: self.player.position)
            if distance < 25 {
                node.removeFromParent()
                self.playerHit()
            }
        }
    }
    
//    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
//        movePlayer(touches: touches)
//    }
//    
//    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
//        movePlayer(touches: touches)
//    }
//    
//    
//    func movePlayer(touches: Set<UITouch>) {
//        guard let touch = touches.first else { return }
//        let location = touch.location(in: self)
//        
//        let radius: CGFloat = 15
//        let minX = radius
//        let maxX = size.width - radius
//        let minY = radius
//        let maxY = size.height - radius
//        
//        player.position = CGPoint(
//            x: max(minX, min(maxX, location.x)),
//            y: max(minY, min(maxY, location.y))
//        )
//    }
//    override func update(_ currentTime: TimeInterval) {
//        enumerateChildNodes(withName: "projectile") { node, _ in
//            let distance = node.position.distance(to: self.player.position)
//            if distance < 25 {
//                node.removeFromParent()
//                self.playerHit()
//            }
//        }
//    }
    
    func spawnProjectile() {
        let projectile = SKShapeNode(circleOfRadius: 10)
        projectile.fillColor = .yellow
        projectile.name = "projectile"
        projectile.position = CGPoint(
            x: size.width - 20,
            y: CGFloat.random(in: 20...(size.height - 20))
        )
        addChild(projectile)
        
        let moveLeft = SKAction.moveTo(x: -20, duration: 2.5)
        let remove = SKAction.removeFromParent()
        projectile.run(SKAction.sequence([moveLeft, remove]))
    }
    
    func playerHit() {
        hp -= 1
        
        // visual feedback: player kedip merah-putih sesaat
        let flashWhite = SKAction.run { [weak self] in self?.player.fillColor = .white }
        let flashRed = SKAction.run { [weak self] in self?.player.fillColor = .red }
        let wait = SKAction.wait(forDuration: 0.1)
        player.run(SKAction.sequence([flashWhite, wait, flashRed]))
    }
}

extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        return sqrt(pow(point.x - x, 2) + pow(point.y - y, 2))
    }
}
