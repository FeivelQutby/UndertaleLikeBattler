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
    func didWinEncounter(enemyDef: Enemy)
    func didUpdateEnemyHP(_ hp: Int, maxHP: Int)
    func didStartEncounter(name: String, spriteName: String, frameCount: Int)
    func didUpdateAttackCooldown(_ isOnCooldown: Bool)
}

enum BattlePhase {
    case dodge
    case attack
}

enum DodgePattern: CaseIterable {
    case fallingColumn      // projectile jatuh dari kanan (yang udah ada)
    case verticalRain       // projectile jatuh dari atas ke bawah
    case sweepWave          // beberapa projectile masuk barengan dari kanan, ada 1 celah aman
    case diagonalCross      // projectile dari 2 sudut berlawanan
    case radialBurst        // projectile muncul dari tengah, nyebar ke segala arah
    case wallGap          // BARU
    case telegraphedStrike // BARU
    case shrinkingZone    // BARU
    case curvedProjectile // BARU
    case comboRainAndColumn // BARU — gabungan 2 pattern
}


class BattleScene: SKScene {
    var player: SKNode!
    var playerSpriteNode: SKSpriteNode!
    var enemy: SKNode! // diubah dari SKSpriteNode! jadi SKNode! (container)
    var enemySpriteNode: SKSpriteNode! // BARU — sprite visual, child dari enemy
    var enemyIdleFrames: [SKTexture] = []
    var enemyRunFrames: [SKTexture] = []
    var enemyFacingRight = true
    var lastEnemyPosition: CGPoint = .zero
    var isEnemyEntranceComplete = false
    var isEnemyMoving = false
    
    let baseDisplaySize: CGFloat = 48 // ukuran tampil buat Idle (kanvas asli 32x32)
    let idleNativeSize: CGFloat = 32
    let walkNativeSize: CGFloat = 64
    
    var isAttackOnCooldown = false
    let attackCooldownDuration: TimeInterval = 0.6 // jeda setelah swing sebelum bisa swing lagi
    let attackWindupDuration: TimeInterval = 0.15 // delay sebelum swing "kena", biar ada bobot
    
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
    let attackDuration: TimeInterval = 6.0
    
    var enemyMaxHP: Int = 8
    var enemyHP: Int = 0 {
        didSet {
            battleDelegate?.didUpdateEnemyHP(enemyHP, maxHP: enemyMaxHP)
        }
    }
    var facingDirection: FacingDirection = .down
    var meleeRange: CGFloat = 60
    var maxHP: Int = 3 // BARU
    
    var hasSwordEquipped: Bool = false // BARU — property class-level yang benar
    var weaponSprite: SKSpriteNode?
    
    enum FacingDirection {
        case up, down, left, right
    }
    
    var isCheckingZone = false
    var zoneShrinkStartTime: TimeInterval = 0
    var zoneShrinkDuration: TimeInterval = 0
    
    var currentEnemyDef: Enemy?
    var battleNumber: Int = 1
    
    var idleFrames: [SKTexture] = []
    var walkFrames: [SKTexture] = []
    var isWalking = false
    
    var enemyMovementElapsed: TimeInterval = 0
    var enemyBasePosition: CGPoint = .zero
    
    var playerHitboxRadius: CGFloat {
        return (playerSpriteNode.size.width / 2) * 0.6 // 60% dari setengah lebar sprite — sedikit lebih kecil dari visual
    }

    var enemyHitboxRadius: CGFloat {
        return (enemySpriteNode.size.width / 2) * 0.6
    }
    
    
    override func didMove(to view: SKView) {
        backgroundColor = .black
        
        let border = SKShapeNode(rectOf: size)
        border.strokeColor = .white
        border.lineWidth = 3
        border.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(border)
        
        idleFrames = loadFrames(imageName: "PlayerIdle", frameCount: 4)
        walkFrames = loadFrames(imageName: "PlayerRun", frameCount: 6)
        
        playerSpriteNode = SKSpriteNode(texture: idleFrames[0])
        playerSpriteNode.size = CGSize(width: baseDisplaySize, height: baseDisplaySize)
        playerSpriteNode.anchorPoint = CGPoint(x: 0.5, y: 0) // BARU — anchor di bawah, bukan tengah
        playerSpriteNode.position = CGPoint(x: 0, y: -baseDisplaySize / 2) // BARU — offset biar "kaki" pas di titik player.position
        
        player = SKNode()
        player.position = CGPoint(x: size.width / 2, y: size.height / 2)
        player.addChild(playerSpriteNode)
        player.name = "player"
        addChild(player)
        setupWeaponSprite()
        playIdleAnimation()
        
        hp = maxHP
        startNewEncounter()
    }
    
    // MARK: - Phase Management
    
    func startNewEncounter() {
        let (enemyDef, hpMultiplier) = EnemyRoster.enemyFor(battleNumber: battleNumber)
        currentEnemyDef = enemyDef
        enemyMaxHP = Int(Double(enemyDef.maxHP) * hpMultiplier)
        enemyHP = enemyMaxHP
        
        battleDelegate?.didStartEncounter(name: enemyDef.name, spriteName: enemyDef.idleSpriteName, frameCount: enemyDef.idleFrameCount)
        startDodgePhase()
    }
    
    func startDodgePhase() {
        phase = .dodge
        phaseTimer = 0
        
        removeAction(forKey: "spawner")
        
        guard let enemyDef = currentEnemyDef else { return }
        let pattern = enemyDef.allowedPatterns.randomElement()!
        runPattern(pattern, intervalMultiplier: enemyDef.spawnIntervalMultiplier) {
            [weak self] in
            self?.startAttackPhase()
        }
    }
    
    func runPattern(_ pattern: DodgePattern, intervalMultiplier: Double, completion: @escaping () -> Void) {
        switch pattern {
        case .fallingColumn:
            runRepeatedPattern(times: 6, interval: 0.8 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnFallingColumn()
            }
        case .verticalRain:
            runRepeatedPattern(times: 10, interval: 0.5 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnVerticalRain()
            }
        case .sweepWave:
            runRepeatedPattern(times: 4, interval: 1.5 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnSweepWave()
            }
        case .diagonalCross:
            runRepeatedPattern(times: 5, interval: 1.0 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnDiagonalCross()
            }
        case .radialBurst:
            runRepeatedPattern(times: 3, interval: 1.8 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnRadialBurst()
            }
        case .wallGap:
            runRepeatedPattern(times: 4, interval: 2.0 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnWallGap()
            }
        case .telegraphedStrike:
            runRepeatedPattern(times: 5, interval: 1.6 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnTelegraphedStrike()
            }
        case .shrinkingZone:
            runShrinkingZone(completion: completion)
        case .curvedProjectile:
            runRepeatedPattern(times: 6, interval: 0.9 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnCurvedProjectile()
            }
        case .comboRainAndColumn:
            runRepeatedPattern(times: 6, interval: 0.7 * intervalMultiplier, completion: completion) { [weak self] in
                self?.spawnVerticalRain()
                self?.spawnFallingColumn()
            }
        }
    }
    
    // helper generik: jalanin spawnFn sebanyak `times`, jeda `interval` tiap kali, lalu completion
    func runRepeatedPattern(times: Int, interval: TimeInterval, completion: @escaping () -> Void, spawnFn: @escaping () -> Void) {
        var sequence: [SKAction] = []
        
        for _ in 0..<times {
            sequence.append(SKAction.run(spawnFn))
            sequence.append(SKAction.wait(forDuration: interval))
        }
        
        // tunggu sisa projectile terakhir kelar jalan sebelum benar-benar pindah phase
        sequence.append(SKAction.wait(forDuration: 1.0))
        sequence.append(SKAction.run(completion))
        
        run(SKAction.sequence(sequence), withKey: "spawner")
    }
    
    func startAttackPhase() {
        phase = .attack
        phaseTimer = 0
        enemyMovementElapsed = 0
        isEnemyMoving = false
        
        removeAction(forKey: "spawner")
        removeAllChildren(withName: "projectile")
        
        guard let enemyDef = currentEnemyDef else { return }
        
        enemyIdleFrames = loadFrames(imageName: enemyDef.idleSpriteName, frameCount: enemyDef.idleFrameCount)
        enemyRunFrames = enemyDef.runSpriteName.isEmpty
            ? enemyIdleFrames
            : loadFrames(imageName: enemyDef.runSpriteName, frameCount: enemyDef.runFrameCount)
        
        let bigSize: CGFloat = 90
        let normalSize: CGFloat = 60
        
        enemySpriteNode = SKSpriteNode(texture: enemyIdleFrames[0])
        enemySpriteNode.size = CGSize(width: bigSize, height: bigSize)
        enemySpriteNode.anchorPoint = CGPoint(x: 0.5, y: 0) // anchor bawah, sama kayak player
        enemySpriteNode.position = CGPoint(x: 0, y: 0) // akan di-adjust tiap resize
        
        enemy = SKNode()
        enemy.name = "enemy"
        let startPos = CGPoint(x: size.width - 20, y: 20)
        enemy.position = startPos
        enemy.addChild(enemySpriteNode)
        addChild(enemy)
        
        lastEnemyPosition = startPos
        playEnemyIdleAnimation(baseSize: bigSize)
        
        let targetPos = CGPoint(x: size.width / 2, y: size.height / 2)
        enemyBasePosition = targetPos
        
        // entrance: retro-style — bukan smooth easing, tapi beberapa "step" cepat (kesan pixel-hop)
        let stepCount = 4
        var steps: [SKAction] = []
        for i in 1...stepCount {
            let t = CGFloat(i) / CGFloat(stepCount)
            let stepPos = CGPoint(
                x: startPos.x + (targetPos.x - startPos.x) * t,
                y: startPos.y + (targetPos.y - startPos.y) * t
            )
            steps.append(SKAction.move(to: stepPos, duration: 0.08))
        }
        let moveIn = SKAction.sequence(steps)
        
        let scaleStep = SKAction.run { [weak self] in
            self?.resizeEnemySprite(to: normalSize)
        }
        
        let entranceSequence = SKAction.sequence([
            moveIn,
            scaleStep,
            SKAction.wait(forDuration: 0.3) // delay tambahan biar transisi kerasa "settle" dulu sebelum mulai gerak pattern
        ])
        
        isEnemyEntranceComplete = false
        enemy.run(entranceSequence) { [weak self] in
            self?.isEnemyEntranceComplete = true
        }
    }

    func resizeEnemySprite(to newSize: CGFloat) {
        enemySpriteNode.size = CGSize(width: newSize, height: newSize)
    }
    
    func endAttackPhase(won: Bool) {
        enemy?.removeFromParent()
        removeAllChildren(withName: "enemyProjectile")
        
        startDodgePhase()
    }
    
    // MARK: - Pattern implementations
    
    func spawnFallingColumn() {
        let projectile = makeProjectile()
        projectile.position = CGPoint(x: size.width - 20, y: CGFloat.random(in: 20...(size.height - 20)))
        addChild(projectile)
        
        let moveLeft = SKAction.moveTo(x: -20, duration: 2.5)
        projectile.run(SKAction.sequence([moveLeft, SKAction.removeFromParent()]))
    }
    
    func spawnVerticalRain() {
        let projectile = makeProjectile()
        projectile.position = CGPoint(x: CGFloat.random(in: 20...(size.width - 20)), y: size.height + 20)
        addChild(projectile)
        
        let moveDown = SKAction.moveTo(y: -20, duration: 1.8)
        projectile.run(SKAction.sequence([moveDown, SKAction.removeFromParent()]))
    }
    
    func spawnSweepWave() {
        // beberapa projectile masuk bareng dari kanan, ada 1 celah random yang aman
        let laneCount = 5
        let laneHeight = size.height / CGFloat(laneCount)
        let safeLane = Int.random(in: 0..<laneCount)
        
        for lane in 0..<laneCount {
            if lane == safeLane { continue } // skip lane ini, jadi celah aman
            
            let projectile = makeProjectile()
            let y = laneHeight * CGFloat(lane) + laneHeight / 2
            projectile.position = CGPoint(x: size.width - 20, y: y)
            addChild(projectile)
            
            let moveLeft = SKAction.moveTo(x: -20, duration: 2.0)
            projectile.run(SKAction.sequence([moveLeft, SKAction.removeFromParent()]))
        }
    }
    
    func spawnDiagonalCross() {
        // dari kiri-atas ke kanan-bawah
        let p1 = makeProjectile()
        p1.position = CGPoint(x: 0, y: size.height)
        addChild(p1)
        p1.run(SKAction.sequence([
            SKAction.move(to: CGPoint(x: size.width, y: 0), duration: 2.2),
            SKAction.removeFromParent()
        ]))
        
        // dari kanan-atas ke kiri-bawah
        let p2 = makeProjectile()
        p2.position = CGPoint(x: size.width, y: size.height)
        addChild(p2)
        p2.run(SKAction.sequence([
            SKAction.move(to: CGPoint(x: 0, y: 0), duration: 2.2),
            SKAction.removeFromParent()
        ]))
    }
    
    func spawnRadialBurst() {
        let center = CGPoint(x: size.width / 2, y: size.height / 2)
        let count = 8
        
        for i in 0..<count {
            let angle = (CGFloat.pi * 2 / CGFloat(count)) * CGFloat(i)
            let projectile = makeProjectile()
            projectile.position = center
            addChild(projectile)
            
            let distance: CGFloat = 400
            let target = CGPoint(
                x: center.x + cos(angle) * distance,
                y: center.y + sin(angle) * distance
            )
            
            projectile.run(SKAction.sequence([
                SKAction.move(to: target, duration: 1.5),
                SKAction.removeFromParent()
            ]))
        }
    }
    
    // Wall Gap (obstacle statis, ada celah aman)
    func spawnWallGap() {
        let gapCount = 3
        let segmentHeight = size.height / CGFloat(gapCount)
        let safeSegment = Int.random(in: 0..<gapCount)
        
        for i in 0..<gapCount {
            if i == safeSegment { continue } // ini celahnya
            
            let wall = SKShapeNode(rectOf: CGSize(width: 20, height: segmentHeight - 10))
            wall.fillColor = .orange
            wall.name = "projectile"
            wall.position = CGPoint(
                x: size.width - 20,
                y: segmentHeight * CGFloat(i) + segmentHeight / 2
            )
            addChild(wall)
            
            // muncul, diam sebentar (telegraph posisi), baru gerak ke kiri
            wall.alpha = 0
            let fadeIn = SKAction.fadeIn(withDuration: 0.3)
            let holdStill = SKAction.wait(forDuration: 0.5)
            let moveLeft = SKAction.moveTo(x: -20, duration: 1.8)
            wall.run(SKAction.sequence([fadeIn, holdStill, moveLeft, SKAction.removeFromParent()]))
        }
    }
    
    // Telegraphed Strike (warning dulu, baru muncul projectile cepat)
    func spawnTelegraphedStrike() {
        let targetY = CGFloat.random(in: 20...(size.height - 20))
        
        // warning: garis tipis merah transparan sekilas di posisi yang akan diserang
        let warning = SKShapeNode(rectOf: CGSize(width: size.width, height: 30))
        warning.fillColor = .red
        warning.alpha = 0.3
        warning.position = CGPoint(x: size.width / 2, y: targetY)
        addChild(warning)
        
        let warningDuration = 0.6
        warning.run(SKAction.sequence([
            SKAction.wait(forDuration: warningDuration),
            SKAction.removeFromParent()
        ]))
        
        // setelah delay warning, projectile cepat muncul di jalur yang sama
        let spawnStrike = SKAction.run { [weak self] in
            guard let self = self else { return }
            let strike = SKShapeNode(circleOfRadius: 12)
            strike.fillColor = .red
            strike.name = "projectile"
            strike.position = CGPoint(x: self.size.width - 20, y: targetY)
            self.addChild(strike)
            
            let moveLeft = SKAction.moveTo(x: -20, duration: 0.6) // cepat, karena udah di-telegraph
            strike.run(SKAction.sequence([moveLeft, SKAction.removeFromParent()]))
        }
        run(SKAction.sequence([SKAction.wait(forDuration: warningDuration), spawnStrike]))
    }
    
    // Shrinking Zone (area aman menyempit ke tengah)
    func runShrinkingZone(completion: @escaping () -> Void) {
        let indicator = SKShapeNode(rectOf: size)
        indicator.strokeColor = .orange
        indicator.lineWidth = 4
        indicator.fillColor = .clear
        indicator.position = CGPoint(x: size.width / 2, y: size.height / 2)
        indicator.name = "zoneIndicator"
        addChild(indicator)
        
        let shrinkDuration: TimeInterval = 3.0
        let shrinkAction = SKAction.customAction(withDuration: shrinkDuration) { [weak self] node, elapsed in
            guard let self = self else { return }
            let progress = elapsed / CGFloat(shrinkDuration)
            let newWidth = self.size.width * (1.0 - progress * 0.7) // menyempit sampai 30% ukuran asli
            let newHeight = self.size.height * (1.0 - progress * 0.7)
            (node as? SKShapeNode)?.path = CGPath(
                rect: CGRect(x: -newWidth/2, y: -newHeight/2, width: newWidth, height: newHeight),
                transform: nil
            )
        }
        
        indicator.run(shrinkAction)
        
        // cek posisi player relatif ke zone tiap frame selama shrink (pakai timer manual)
        isCheckingZone = true
        zoneShrinkStartTime = CACurrentMediaTime()
        zoneShrinkDuration = shrinkDuration
        
        run(SKAction.sequence([
            SKAction.wait(forDuration: shrinkDuration),
            SKAction.run { [weak self] in
                self?.isCheckingZone = false
                indicator.removeFromParent()
                completion()
            }
        ]))
    }
    
    // Curved Projectile (gerakan sinusoidal)
    func spawnCurvedProjectile() {
        let projectile = makeProjectile()
        let startY = CGFloat.random(in: 100...(size.height - 100))
        projectile.position = CGPoint(x: size.width - 20, y: startY)
        addChild(projectile)
        
        let duration: TimeInterval = 2.2
        let amplitude: CGFloat = 60
        let curveAction = SKAction.customAction(withDuration: duration) { node, elapsed in
            let progress = elapsed / CGFloat(duration)
            let x = self.size.width - 20 - (self.size.width) * progress
            let y = startY + sin(progress * .pi * 4) * amplitude
            node.position = CGPoint(x: x, y: y)
        }
        projectile.run(SKAction.sequence([curveAction, SKAction.removeFromParent()]))
    }
    
    func makeProjectile() -> SKShapeNode {
        let projectile = SKShapeNode(circleOfRadius: 10)
        projectile.fillColor = .yellow
        projectile.name = "projectile"
        return projectile
    }
    
    // MARK: - Update loop
    
    override func update(_ currentTime: TimeInterval) {
        // movement selalu aktif di kedua phase
        let dx = moveDirection.x * moveSpeed * (1.0/60.0)
        let dy = -moveDirection.y * moveSpeed * (1.0/60.0)
        let radius: CGFloat = playerHitboxRadius
        let newX = max(radius, min(size.width - radius, player.position.x + dx))
        let newY = max(radius, min(size.height - radius, player.position.y + dy))
        player.position = CGPoint(x: newX, y: newY)
        
        // update facing direction kalau ada input gerak yang signifikan
        if moveDirection != .zero {
            if !isWalking {
                isWalking = true
                playWalkAnimation()
            }
            
            if abs(moveDirection.x) > abs(moveDirection.y) {
                facingDirection = moveDirection.x > 0 ? .right : .left
            } else {
                facingDirection = moveDirection.y > 0 ? .down : .up
            }
            
            switch facingDirection {
            case .right: player.xScale = 1
            case .left: player.xScale = -1
            case .up, .down: break
            }
        }else {
            if isWalking {
                isWalking = false
                playIdleAnimation()
            }
        }
        
        phaseTimer += 1.0/60.0
        
        switch phase {
        case .dodge:
            checkPlayerHit()
            
        case .attack:
            updateEnemyMovement(deltaTime: 1.0/60.0) // BARU
            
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
    func checkPlayerHit() {
        enumerateChildNodes(withName: "projectile") { node, _ in
                let distance = node.position.distance(to: self.player.position)
                if distance < self.playerHitboxRadius + 10 { // +10 asumsi radius kecil projectile, sesuaikan
                    node.removeFromParent()
                    self.playerHit()
                }
            }
        
        // cek apakah player keluar dari shrinking zone
        if isCheckingZone {
            let elapsed = CACurrentMediaTime() - zoneShrinkStartTime
            let progress = min(elapsed / zoneShrinkDuration, 1.0)
            let currentWidth = size.width * (1.0 - CGFloat(progress) * 0.7)
            let currentHeight = size.height * (1.0 - CGFloat(progress) * 0.7)
            
            let centerX = size.width / 2
            let centerY = size.height / 2
            let halfW = currentWidth / 2
            let halfH = currentHeight / 2
            
            let isOutside = player.position.x < centerX - halfW ||
            player.position.x > centerX + halfW ||
            player.position.y < centerY - halfH ||
            player.position.y > centerY + halfH
            
            if isOutside {
                playerHit()
                isCheckingZone = false // biar nggak kena berkali-kali dalam 1 frame beruntun, cukup 1x per shrink cycle
            }
        }
    }
    
    func playerHit() {
        hp -= 1
        let flashWhite = SKAction.colorize(with: .white, colorBlendFactor: 1.0, duration: 0.05)
        let flashNormal = SKAction.colorize(with: .white, colorBlendFactor: 0.0, duration: 0.05)
        player.run(SKAction.sequence([flashWhite, flashNormal]))    }
    
    // MARK: - Attack phase logic
    
    func performMeleeAttack() {
        guard !isAttackOnCooldown else { return }
        guard enemy != nil else { return }
        
        isAttackOnCooldown = true
        battleDelegate?.didUpdateAttackCooldown(true)
        
        showSwingFeedback()
        
        if weaponSprite != nil {
            playSwingAnimation() // BARU
        }
        
        run(SKAction.sequence([
            SKAction.wait(forDuration: attackWindupDuration),
            SKAction.run { [weak self] in
                self?.resolveMeleeHit()
            }
        ]))
        
        run(SKAction.sequence([
            SKAction.wait(forDuration: attackWindupDuration + attackCooldownDuration),
            SKAction.run { [weak self] in
                self?.isAttackOnCooldown = false
                self?.battleDelegate?.didUpdateAttackCooldown(false)
            }
        ]))
    }

    func resolveMeleeHit() {
        guard let enemy = enemy else { return }
        
        let dx = enemy.position.x - player.position.x
        let dy = enemy.position.y - player.position.y
        let effectiveRange = meleeRange + playerHitboxRadius + enemyHitboxRadius
        
        var isInRange = false
        switch facingDirection {
        case .right:
            isInRange = dx > 0 && dx < effectiveRange && abs(dy) < effectiveRange / 2
        case .left:
            isInRange = dx < 0 && abs(dx) < effectiveRange && abs(dy) < effectiveRange / 2
        case .up:
            isInRange = dy > 0 && dy < effectiveRange && abs(dx) < effectiveRange / 2
        case .down:
            isInRange = dy < 0 && abs(dy) < effectiveRange && abs(dx) < effectiveRange / 2
        }
        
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
            SKAction.colorize(with: .white, colorBlendFactor: 1.0, duration: 0.05),
            SKAction.colorize(with: .white, colorBlendFactor: 0.0, duration: 0.05)
        ])
        enemySpriteNode.run(flash)
        
        if enemyHP <= 0 {
            if let enemyDef = currentEnemyDef {
                battleDelegate?.didWinEncounter(enemyDef: enemyDef)
            }
            enemy?.removeFromParent()
            isPaused = true
        }
    }
    
    func updateEnemyMovement(deltaTime: TimeInterval) {
        guard isEnemyEntranceComplete else { return } // BARU — tunggu entrance kelar dulu
        guard let enemyDef = currentEnemyDef, let enemy = enemy else { return }
        enemyMovementElapsed += deltaTime
        
        let shouldMove = enemyDef.movementPattern != .stationary
        if shouldMove != isEnemyMoving {
            isEnemyMoving = shouldMove
            if isEnemyMoving {
                playEnemyRunAnimation(baseSize: 60)
            } else {
                playEnemyIdleAnimation(baseSize: 60)
            }
        }
        
        let margin: CGFloat = 40
        let previousPosition = enemy.position
        
        switch enemyDef.movementPattern {
        case .stationary:
            break
        case .circling:
            let radius: CGFloat = 60
            let speed: CGFloat = 1.5
            let angle = CGFloat(enemyMovementElapsed) * speed
            enemy.position = CGPoint(x: enemyBasePosition.x + cos(angle) * radius, y: enemyBasePosition.y + sin(angle) * radius)
        case .pingPong:
            let amplitude: CGFloat = 80
            let speed: CGFloat = 1.2
            let offset = sin(CGFloat(enemyMovementElapsed) * speed) * amplitude
            enemy.position = CGPoint(x: enemyBasePosition.x + offset, y: enemyBasePosition.y)
        case .fleeFromPlayer:
            let fleeSpeed: CGFloat = 80
            let dx = enemy.position.x - player.position.x
            let dy = enemy.position.y - player.position.y
            let distance = sqrt(dx*dx + dy*dy)
            if distance < 120 && distance > 0 {
                let dirX = dx / distance
                let dirY = dy / distance
                var newX = enemy.position.x + dirX * fleeSpeed * CGFloat(deltaTime)
                var newY = enemy.position.y + dirY * fleeSpeed * CGFloat(deltaTime)
                newX = max(margin, min(size.width - margin, newX))
                newY = max(margin, min(size.height - margin, newY))
                enemy.position = CGPoint(x: newX, y: newY)
            }
        case .randomTeleport:
            if Int(enemyMovementElapsed * 10) % 15 == 0 && enemyMovementElapsed > 0.1 {
                let newX = CGFloat.random(in: margin...(size.width - margin))
                let newY = CGFloat.random(in: margin...(size.height - margin))
                enemy.run(SKAction.move(to: CGPoint(x: newX, y: newY), duration: 0.3))
            }
        }
        
        // BARU — facing direction berdasarkan arah gerak horizontal
        let deltaX = enemy.position.x - previousPosition.x
        if abs(deltaX) > 0.1 { // threshold kecil biar nggak flip-flop di gerakan super minor
            let movingRight = deltaX > 0
            if movingRight != enemyFacingRight {
                enemyFacingRight = movingRight
                enemy.xScale = movingRight ? 1 : -1
            }
        }
    }
    
    // MARK: Animation
    
    func loadIconGrid(imageName: String, columns: Int, rows: Int) -> [SKTexture] {
        let sheetTexture = SKTexture(imageNamed: imageName)
        var icons: [SKTexture] = []
        let cellWidth: CGFloat = 1.0 / CGFloat(columns)
        let cellHeight: CGFloat = 1.0 / CGFloat(rows)
        
        for row in 0..<rows {
            for col in 0..<columns {
                // y dihitung dari bawah (0.0) ke atas (1.0), sementara grid biasanya dibaca dari atas
                let rect = CGRect(
                    x: CGFloat(col) * cellWidth,
                    y: 1.0 - CGFloat(row + 1) * cellHeight,
                    width: cellWidth,
                    height: cellHeight
                )
                let texture = SKTexture(rect: rect, in: sheetTexture)
                texture.filteringMode = .nearest
                icons.append(texture)
            }
        }
        
        return icons
    }
    
    func loadFrames(imageName: String, frameCount: Int) -> [SKTexture] {
        let sheetTexture = SKTexture(imageNamed: imageName)
        var frames: [SKTexture] = []
        
        let frameWidth: CGFloat = 1.0 / CGFloat(frameCount)
        
        for i in 0..<frameCount {
            let rect = CGRect(x: CGFloat(i) * frameWidth, y: 0, width: frameWidth, height: 1.0)
            let frameTexture = SKTexture(rect: rect, in: sheetTexture)
            frameTexture.filteringMode = .nearest // PENTING buat pixel art — biar nggak blur
            frames.append(frameTexture)
        }
        
        return frames
    }
    
    
    func playIdleAnimation() {
        playerSpriteNode.size = CGSize(width: baseDisplaySize, height: baseDisplaySize)
        playerSpriteNode.removeAction(forKey: "moveAnim")
        let anim = SKAction.animate(with: idleFrames, timePerFrame: 0.2, resize: false, restore: true)
        playerSpriteNode.run(SKAction.repeatForever(anim), withKey: "moveAnim")
    }
    
    func playWalkAnimation() {
        let scaleRatio = walkNativeSize / idleNativeSize // = 2.0
        playerSpriteNode.size = CGSize(width: baseDisplaySize * scaleRatio, height: baseDisplaySize * scaleRatio)
        playerSpriteNode.removeAction(forKey: "moveAnim")
        let anim = SKAction.animate(with: walkFrames, timePerFrame: 0.12, resize: false, restore: true)
        playerSpriteNode.run(SKAction.repeatForever(anim), withKey: "moveAnim")
    }
        
    func playEnemyIdleAnimation(baseSize: CGFloat) {
        enemySpriteNode.size = CGSize(width: baseSize, height: baseSize)
        enemySpriteNode.removeAction(forKey: "enemyAnim")
        let anim = SKAction.animate(with: enemyIdleFrames, timePerFrame: 0.2, resize: false, restore: true)
        enemySpriteNode.run(SKAction.repeatForever(anim), withKey: "enemyAnim")
    }

    func playEnemyRunAnimation(baseSize: CGFloat) {
        guard let enemyDef = currentEnemyDef else { return }
        let scaleRatio = enemyDef.runNativeSize / enemyDef.idleNativeSize
        enemySpriteNode.size = CGSize(width: baseSize * scaleRatio, height: baseSize * scaleRatio)
        enemySpriteNode.removeAction(forKey: "enemyAnim")
        let anim = SKAction.animate(with: enemyRunFrames, timePerFrame: 0.12, resize: false, restore: true)
        enemySpriteNode.run(SKAction.repeatForever(anim), withKey: "enemyAnim")
    }
    
    // MARK: Weapons
    func setupWeaponSprite() {
        guard hasSwordEquipped, let playerContainer = player else { return }
        
        let sprite = SKSpriteNode(imageNamed: "iron_sword")
        sprite.size = CGSize(width: 28, height: 28)
        sprite.anchorPoint = CGPoint(x: 0.1, y: 0.5)
        sprite.position = CGPoint(x: 15, y: 10)
        sprite.zRotation = -0.3
        sprite.zPosition = 1
        playerContainer.addChild(sprite)
        
        weaponSprite = sprite
    }

    func playSwingAnimation() {
        guard let weaponSprite = weaponSprite else { return }
        let swingBack = SKAction.rotate(toAngle: -0.8, duration: 0.05)
        let swingForward = SKAction.rotate(toAngle: 1.2, duration: attackWindupDuration)
        let returnToRest = SKAction.rotate(toAngle: -0.3, duration: 0.2)
        weaponSprite.run(SKAction.sequence([swingBack, swingForward, returnToRest]))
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
