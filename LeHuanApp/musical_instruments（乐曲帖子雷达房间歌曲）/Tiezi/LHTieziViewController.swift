//
//  LHTieziViewController.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit

let fdygap:CGFloat = 12

let lh_tiezi_gap:CGFloat = 20

let lh_tiezi_Count:Int = 1

class LHTieziViewController: LHBaseViewController,UICollectionViewDataSource,UICollectionViewDelegate {

    @IBOutlet weak var collectionView: UICollectionView!
    
    public var selectedCell: LHTieziViewControllerCell?
    
    lazy var dataSource:[LHModel] = LHTieDB.shared.model.arr
    
    private var _statusBarIsHidden = false {
        didSet {
            UIView.animate(withDuration: 0.25) {
                self.setNeedsStatusBarAppearanceUpdate()
            }
        }
    }

    override var prefersStatusBarHidden: Bool { _statusBarIsHidden }

    override var preferredStatusBarUpdateAnimation: UIStatusBarAnimation { .slide }

    override func viewDidLoad() {
        super.viewDidLoad()
        
        fmakeTfunc("帖子".localized())
        
//        collectionView.register(Cell.self, forCellWithReuseIdentifier: Cell.Iden)
        collectionView.register(LHTieziViewControllerCell.self, forCellWithReuseIdentifier: "LHTieziViewControllerCell")
        
        collectionView.reloadData()
    }
    
    // MARK: UICollectionViewDataSource
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1;
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.dataSource.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        let cell:LHTieziViewControllerCell = collectionView.dequeueReusableCell(withReuseIdentifier: "LHTieziViewControllerCell", for: indexPath) as! LHTieziViewControllerCell
        cell.image = self.dataSource[indexPath.row].image
        cell.textViewText = self.dataSource[indexPath.row].ftext
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didHighlightItemAt indexPath: IndexPath) {
        guard let cell = collectionView.cellForItem(at: indexPath) as? LHTieziViewControllerCell else { return }
        UIView.animate(withDuration: 0.1) {
            cell.bgView.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }
    }

    func collectionView(_ collectionView: UICollectionView, didUnhighlightItemAt indexPath: IndexPath) {
        guard let cell = collectionView.cellForItem(at: indexPath) as? LHTieziViewControllerCell else { return }
        UIView.animate(withDuration: 0.3) {
            cell.bgView.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard let cell = collectionView.cellForItem(at: indexPath) as? LHTieziViewControllerCell else { return }
        selectedCell = cell

        let detailVC = LHTieziDetailViewController()
        detailVC.textView.text = cell.textViewText
        detailVC.imageView.image = cell.image
        detailVC.dismissCallback = { [weak self] in
            self?._statusBarIsHidden = false
        }
        _statusBarIsHidden = true
        present(detailVC, animated: true)
        
//        LHHisDB.shared.model.arr.append(self.dataSource[indexPath.row])
        LHHisDB.shared.model.arr.insert(self.dataSource[indexPath.row], at: 0)
        LHHisDB.shared.model = LHHisDB.shared.model;
    }
}

