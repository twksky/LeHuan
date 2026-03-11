//
//  LHTieziPresentationController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit

class LHTieziPresentationController: UIPresentationController {
    private let _blurView = UIVisualEffectView(effect: nil)
    
    override var shouldRemovePresentersView: Bool { false }
    
    override func presentationTransitionWillBegin() {
        guard let view = containerView else { return }
        _blurView.translatesAutoresizingMaskIntoConstraints = false
        _blurView.frame = view.bounds
        view.addSubview(_blurView)
        _blurView.alpha = 0.0
        
        presentingViewController.beginAppearanceTransition(false, animated: false)
        presentedViewController.transitionCoordinator?.animate(alongsideTransition: { [weak self] _ in
            self?._blurView.effect = UIBlurEffect(style: .light)
            self?._blurView.alpha = 1.0
        })
    }
    
    override func presentationTransitionDidEnd(_ completed: Bool) {
        presentingViewController.endAppearanceTransition()
    }
    
    override func dismissalTransitionWillBegin() {
        presentingViewController.beginAppearanceTransition(true, animated: true)
        presentedViewController.transitionCoordinator?.animate(alongsideTransition: { [weak self] _ in
            self?._blurView.alpha = 0.0
        })
    }
    
    override func dismissalTransitionDidEnd(_ completed: Bool) {
        presentingViewController.endAppearanceTransition()
        if completed {
            _blurView.removeFromSuperview()
        }
    }
    
}
