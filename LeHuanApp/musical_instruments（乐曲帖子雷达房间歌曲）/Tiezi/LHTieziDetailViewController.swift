//
//  LHTieziDetailViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit

class LHTieziDetailViewController: LHBaseViewController {

    public var imageView: UIImageView { _scrollView.imageView }
    public var textView: UITextView { _scrollView.textView }
    
    private let _scrollView = _ScrollView()
    
    override var prefersStatusBarHidden: Bool { true }
    
    @IBOutlet public weak var lh_closeBtn: UIButton!
    
    override init(nibName nibNameOrNil: String?, bundle nibBundleOrNil: Bundle?) {
        super.init(nibName: nibNameOrNil, bundle: nibBundleOrNil)
        modalPresentationStyle = .custom
        transitioningDelegate = self
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white
        view.layer.masksToBounds = true
        
        _scrollView.delegate = self
        _scrollView.frame = view.bounds
        view.addSubview(_scrollView)
        if #available(iOS 11.0, *) {
            _scrollView.contentInsetAdjustmentBehavior = .never
        } else {
            automaticallyAdjustsScrollViewInsets = false
        }
        
        self.fAnimationSelectedView = imageView
        
        view.bringSubviewToFront(self.lh_closeBtn)
        
        
        let windowWidth = UIScreen.main.bounds.width
        let width = windowWidth - 40.0
        textView.frame = CGRect(x: 20.0, y: 540.0, width: width, height: textView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height + 50.0)
        _scrollView.addSubview(textView)
        _scrollView.contentSize = CGSize(width: windowWidth, height: imageView.bounds.height + 40.0 + textView.bounds.height + 50.0)
        
    }
    
    var dismissCallback: (() -> Void)?

    @IBAction func lh_closeAct(_ sender: Any) {
        _scrollView.setContentOffset(CGPoint(x: 0, y: 0), animated: false)
        dismiss(animated: true)
        dismissCallback?()
    }
    
}

extension LHTieziDetailViewController: UIViewControllerTransitioningDelegate{
    
    func animationController(forPresented presented: UIViewController, presenting: UIViewController, source: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        LHTieziAnimationTransition(animationType: .present)
    }

    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        LHTieziAnimationTransition(animationType: .dismiss)
    }

    func presentationController(forPresented presented: UIViewController, presenting: UIViewController?, source: UIViewController) -> UIPresentationController? {
        LHTieziPresentationController(presentedViewController: presented, presenting: presenting)
    }
    
}

extension LHTieziDetailViewController: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        
    }
    
}

extension LHTieziDetailViewController {
    
    private class _ScrollView: UIScrollView {
        
        public var imageView: UIImageView { _imageView }
        public var textView: UITextView { _textView }
        
        private let _imageView: UIImageView = {
            let imageView = UIImageView()
            imageView.isUserInteractionEnabled = true
            imageView.contentMode = .scaleAspectFill
            imageView.layer.masksToBounds = true
            return imageView
        }()
        
        private let _textView: UITextView = {
            let textView = UITextView()
            textView.font = .boldSystemFont(ofSize: 15.0)
            textView.textColor = .gray
            textView.isEditable = false
            return textView
        }()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            let windowWidth = UIScreen.main.bounds.width
            _imageView.frame = CGRect(x: 0.0, y: 0.0, width: windowWidth, height: 500.0)
            addSubview(_imageView)
            
            let width = windowWidth - 40.0
            _textView.frame = CGRect(x: 20.0, y: 540.0, width: width, height: _textView.sizeThatFits(CGSize(width: width, height: .greatestFiniteMagnitude)).height + 50.0)
            addSubview(_textView)
            
            contentSize = CGSize(width: windowWidth, height: _imageView.bounds.height + 40.0 + _textView.bounds.height + 50.0)
        }
        
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
        
    }
    
}
