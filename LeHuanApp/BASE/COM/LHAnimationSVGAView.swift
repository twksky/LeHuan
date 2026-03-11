//
//  LHAnimationSVGAView.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

import UIKit
import SVGAPlayer
import Cupcake

class LHAnimationSVGAView: UIView, SVGAPlayerDelegate {

    private var parser: SVGAParser = SVGAParser()
    lazy var player: SVGAPlayer = {
        player = SVGAPlayer(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
        player.delegate = self
        isUserInteractionEnabled = false
        addSubview(player)
        
        if isC {
            player.center = CGPoint(x: frame.width / 2, y: frame.height / 2)
        } else {
            player.frame = CGRect(x: 0, y: 0, width: frame.width, height: frame.height)
        }
        return player
    }()
    private var imageView: UIImageView?
    var isC: Bool = false

    private var _imageView: UIImageView {
        if imageView == nil {
            imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: frame.width, height: frame.height))
            imageView?.isUserInteractionEnabled = false
            if let imageView = imageView {
                addSubview(imageView)
            }
        }
        return imageView!
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        _imageView.frame.size = CGSize(width: frame.width, height: frame.height)

        if isC {
            player.frame.size = CGSize(width: frame.width, height: frame.width / 270 * 400)
            player.center = CGPoint(x: frame.width / 2, y: frame.height / 2)
        } else {
            player.frame = CGRect(x: 0, y: 0, width: frame.width, height: frame.height)
        }
    }
    
    func animationStillWithSVGA(svgaName: String) {
        autoreleasepool {
            parser.parse(withNamed: svgaName, in: nil, completionBlock: { [weak self] videoItem in
                guard let self = self else { return }
                self.isUserInteractionEnabled = true
                self.player.loops = 999999999
                self.player.videoItem = videoItem
                self.start()
            }, failureBlock: { error in
                print("SVGA parsing failed: errorerrorerrorerrorerrorerrorerrorerrorerrorerrorerrorerrorerrorerrorerror")
            })
        }
    }

    func clear() {
        player.removeFromSuperview()
//        self.player = nil
        NotificationCenter.default.removeObserver(self)
    }

    func stop() {
        player.stopAnimation()
    }

    func start() {
        player.startAnimation()
    }

    func pause() {
        player.pauseAnimation()
    }

    func appBack() {
        // Handle app entering background
    }

    func appActive() {
        player.startAnimation()
    }
}

