//
//  IdlePreviewScene.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 28/07/26.
//


import SpriteKit

class IdlePreviewScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = .clear
        
        let idleFrames = loadIdleFrames()
        let sprite = SKSpriteNode(texture: idleFrames[0])
        sprite.size = CGSize(width: 80, height: 80)
        sprite.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(sprite)
        
        let anim = SKAction.animate(with: idleFrames, timePerFrame: 0.2, resize: false, restore: true)
        sprite.run(SKAction.repeatForever(anim))
    }
    
    func loadIdleFrames() -> [SKTexture] {
        let sheetTexture = SKTexture(imageNamed: "PlayerIdle") // sesuaikan nama asset player
        var frames: [SKTexture] = []
        let frameCount = 4
        let frameWidth: CGFloat = 1.0 / CGFloat(frameCount)
        
        for i in 0..<frameCount {
            let rect = CGRect(x: CGFloat(i) * frameWidth, y: 0, width: frameWidth, height: 1.0)
            let frameTexture = SKTexture(rect: rect, in: sheetTexture)
            frameTexture.filteringMode = .nearest
            frames.append(frameTexture)
        }
        return frames
    }
}
