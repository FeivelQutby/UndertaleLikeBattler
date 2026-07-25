//
//  BattleScene.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 23/07/26.
//

import SpriteKit

protocol BattleSceneDelegate: AnyObject {
    func didUpdateHP(_ hp: Int)
    func didGameOver()
    func didChangePhase(_ phase: BattlePhase)
    func didWinEncounter()
    func didUpdateEnemyHP(_ hp: Int, maxHP: Int)
}

enum BattlePhase {
    case dodge
    case attack
}



class BattleScene: SKScene {
    var player: SKShapeNode!
    var enemy: SKShapeNode!
    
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
    
    var moveDirection: CGPoint = .zero
    let moveSpeed: CGFloat = 200
    
    var aimDirection: CGPoint = .zero
    var shouldFireProjectile = false // di-trigger dari SwiftUI pas tap attack button
    
    var phase: BattlePhase = .dodge {
        didSet {
            battleDelegate?.didChangePhase(phase)
        }
    }
    var phaseTimer: TimeInterval = 0
    let dodgeDuration: TimeInterval = 5.0
    let attackDuration: TimeInterval = 10.0
    
    var enemyMaxHP: Int = 8
    var enemyHP: Int = 0 {
        didSet {
            battleDelegate?.didUpdateEnemyHP(enemyHP, maxHP: enemyMaxHP)
        }
    }
    var facingDirection: FacingDirection = .down
    var meleeRange: CGFloat = 60
    var maxHP: Int = 3 // BARU
    
    enum FacingDirection {
        case up, down, left, right
    }
    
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
        
        hp = maxHP
        
//        startDodgePhase()
        startNewEncounter()
    }
    
    // MARK: - Phase Management
    
    func startNewEncounter() {
        enemyHP = enemyMaxHP
        startDodgePhase()
    }
    
    func startDodgePhase() {
        phase = .dodge
        phaseTimer = 0
        
        removeAction(forKey: "spawner")
        let spawnAction = SKAction.run { [weak self] in self?.spawnProjectile() }
        let wait = SKAction.wait(forDuration: 1.0)
        run(SKAction.repeatForever(SKAction.sequence([spawnAction, wait])), withKey: "spawner")
    }
    
    func startAttackPhase() {
        phase = .attack
        phaseTimer = 0
        
        removeAction(forKey: "spawner")
        removeAllChildren(withName: "projectile") // bersihin sisa projectile dodge phase
        
        enemy = SKShapeNode(circleOfRadius: 25)
        enemy.fillColor = .purple
        enemy.name = "enemy"
        enemy.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(enemy)
    }
    
    func endAttackPhase(won: Bool) {
        enemy?.removeFromParent()
        removeAllChildren(withName: "enemyProjectile")
        
        if won {
            battleDelegate?.didWinEncounter()
        }
        startDodgePhase()
    }
    
    // MARK: - Update loop
    
    override func update(_ currentTime: TimeInterval) {
        // movement selalu aktif di kedua phase
        let dx = moveDirection.x * moveSpeed * (1.0/60.0)
        let dy = -moveDirection.y * moveSpeed * (1.0/60.0)
        let radius: CGFloat = 15
        let newX = max(radius, min(size.width - radius, player.position.x + dx))
        let newY = max(radius, min(size.height - radius, player.position.y + dy))
        player.position = CGPoint(x: newX, y: newY)
        
        // update facing direction kalau ada input gerak yang signifikan
        if moveDirection != .zero {
            if abs(moveDirection.x) > abs(moveDirection.y) {
                facingDirection = moveDirection.x > 0 ? .right : .left
            } else {
                facingDirection = moveDirection.y > 0 ? .up : .down
            }
        }
        
        phaseTimer += 1.0/60.0
        
        switch phase {
        case .dodge:
            checkPlayerHit()
            if phaseTimer >= dodgeDuration {
                startAttackPhase()
            }
            
        case .attack:
            if shouldFireProjectile {
                performMeleeAttack()
                shouldFireProjectile = false
            }
            
            if phaseTimer >= attackDuration {
                endAttackPhase(won: false)
            }
        }
    }
    
    // MARK: - Dodge phase logic
    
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
    
    func checkPlayerHit() {
        enumerateChildNodes(withName: "projectile") { node, _ in
            let distance = node.position.distance(to: self.player.position)
            if distance < 25 {
                node.removeFromParent()
                self.playerHit()
            }
        }
    }
    
    func playerHit() {
        hp -= 1
        let flashWhite = SKAction.run { [weak self] in self?.player.fillColor = .white }
        let flashRed = SKAction.run { [weak self] in self?.player.fillColor = .red }
        let wait = SKAction.wait(forDuration: 0.1)
        player.run(SKAction.sequence([flashWhite, wait, flashRed]))
    }
    
    // MARK: - Attack phase logic
    
    func performMeleeAttack() {
        guard let enemy = enemy else { return }
        
        // hitung posisi target relatif ke player, berdasarkan facing direction
        let dx = enemy.position.x - player.position.x
        let dy = enemy.position.y - player.position.y
        
        var isInRange = false
        
        switch facingDirection {
        case .right:
            isInRange = dx > 0 && dx < meleeRange && abs(dy) < meleeRange / 2
        case .left:
            isInRange = dx < 0 && abs(dx) < meleeRange && abs(dy) < meleeRange / 2
        case .up:
            isInRange = dy > 0 && dy < meleeRange && abs(dx) < meleeRange / 2
        case .down:
            isInRange = dy < 0 && abs(dy) < meleeRange && abs(dx) < meleeRange / 2
        }
        
        // visual swing feedback (opsional, sementara flash aja)
        showSwingFeedback()
        
        if isInRange {
            enemyHit()
        }
    }
    
    func showSwingFeedback() {
        // placeholder visual: kotak putih sekilas di arah swing, biar user liat "attack terjadi"
        let swingIndicator = SKShapeNode(rectOf: CGSize(width: meleeRange, height: meleeRange / 2))
        swingIndicator.fillColor = .white
        swingIndicator.alpha = 0.4
        
        var offset = CGPoint.zero
        switch facingDirection {
        case .right: offset = CGPoint(x: meleeRange / 2, y: 0)
        case .left: offset = CGPoint(x: -meleeRange / 2, y: 0)
        case .up: offset = CGPoint(x: 0, y: meleeRange / 2)
        case .down: offset = CGPoint(x: 0, y: -meleeRange / 2)
        }
        
        swingIndicator.position = CGPoint(
            x: player.position.x + offset.x,
            y: player.position.y + offset.y
        )
        addChild(swingIndicator)
        
        swingIndicator.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.15),
            SKAction.removeFromParent()
        ]))
    }
    
    
    func enemyHit() {
        enemyHP -= 1
        let flash = SKAction.sequence([
            SKAction.run { [weak self] in self?.enemy.fillColor = .white },
            SKAction.wait(forDuration: 0.1),
            SKAction.run { [weak self] in self?.enemy.fillColor = .purple }
        ])
        enemy.run(flash)
        
        if enemyHP <= 0 {
            endAttackPhase(won: true)
        }
    }
}

extension CGPoint {
    func distance(to point: CGPoint) -> CGFloat {
        return sqrt(pow(point.x - x, 2) + pow(point.y - y, 2))
    }
}

extension SKNode {
    func removeAllChildren(withName name: String) {
        enumerateChildNodes(withName: name) { node, _ in
            node.removeFromParent()
        }
    }
}
