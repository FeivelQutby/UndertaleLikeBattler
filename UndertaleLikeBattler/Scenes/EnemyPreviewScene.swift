//
//  EnemyPreviewScene.swift
//  UndertaleLikeBattler
//
//  Created by Feivel Qutby on 29/07/26.
//


import SpriteKit

class EnemyPreviewScene: SKScene {
    var spriteName: String
    var frameCount: Int
    
    init(spriteName: String, frameCount: Int, size: CGSize) {
        self.spriteName = spriteName
        self.frameCount = frameCount
        super.init(size: size)
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func didMove(to view: SKView) {
        backgroundColor = .clear
        guard !spriteName.isEmpty else { return }
        
        let sheetTexture = SKTexture(imageNamed: spriteName)
        var frames: [SKTexture] = []
        let frameWidth: CGFloat = 1.0 / CGFloat(frameCount)
        for i in 0..<frameCount {
            let rect = CGRect(x: CGFloat(i) * frameWidth, y: 0, width: frameWidth, height: 1.0)
            let tex = SKTexture(rect: rect, in: sheetTexture)
            tex.filteringMode = .nearest
            frames.append(tex)
        }
        
        let sprite = SKSpriteNode(texture: frames[0])
        sprite.size = CGSize(width: 70, height: 70)
        sprite.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(sprite)
        
        let anim = SKAction.animate(with: frames, timePerFrame: 0.2, resize: false, restore: true)
        sprite.run(SKAction.repeatForever(anim))
    }
}
