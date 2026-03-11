//
//  LHTakePhotoTool.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import Photos

class LHTakePhotoTool: NSObject, TZImagePickerControllerDelegate, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    static let shared = LHTakePhotoTool()
    
    private override init() {
        super.init()
    }
    
    private lazy var imagePickerController: UIImagePickerController = {
        let picker = UIImagePickerController()
        picker.delegate = self
        picker.navigationBar.barTintColor = Global_lh_Current_VC.navigationController?.navigationBar.barTintColor
        picker.navigationBar.tintColor = Global_lh_Current_VC.navigationController?.navigationBar.tintColor
        
        let tzBarItem: UIBarButtonItem
        let barItem: UIBarButtonItem
        
        tzBarItem = UIBarButtonItem.appearance(whenContainedInInstancesOf: [TZImagePickerController.self])
        barItem = UIBarButtonItem.appearance(whenContainedInInstancesOf: [UIImagePickerController.self])
        
        if let titleTextAttributes = tzBarItem.titleTextAttributes(for: .normal) {
            barItem.setTitleTextAttributes(titleTextAttributes, for: .normal)
        }
        
        return picker
    }()
    
    private var imageBlock: ((UIImage) -> Void)?
    private var clip: Bool = false
    private var video: Bool = false
    private var operationQueue = OperationQueue()
    
    func takePhotoFunc(_ block: @escaping (UIImage) -> Void) {
        clip = false
        takePhoto(block, line: false)
    }
    
    func takeAlbumFunc(_ block: @escaping (UIImage) -> Void) {
        clip = false
        openAlbum(block)
    }
    
    func takeClipPhotoFunc(_ block: @escaping (UIImage) -> Void) {
        clip = true
        takePhoto(block, line: false)
    }
    
    func takeClipAlbumFunc(_ block: @escaping (UIImage) -> Void) {
        clip = true
        openAlbum(block)
    }
    
    private func takePhoto(_ block: @escaping (UIImage) -> Void, line: Bool) {
        imageBlock = block
        let authStatus = AVCaptureDevice.authorizationStatus(for: .video)
        if authStatus == .restricted || authStatus == .denied {
            presentSettingsAlert(title: "无法使用相机", message: "请在设置-隐私-相机中允许访问相机")
        } else if authStatus == .notDetermined {
            AVCaptureDevice.requestAccess(for: .video) { granted in
                if granted {
                    DispatchQueue.main.async {
                        self.takePhotoFunc(block)
                    }
                }
            }
        } else {
            presentCamera()
        }
    }
    
    private func openAlbum(_ block: @escaping (UIImage) -> Void) {
        imageBlock = block
        
        let imagePicker = TZImagePickerController(maxImagesCount: 1, columnNumber: 4, delegate: self)
        imagePicker?.allowPickingImage = true
        imagePicker?.allowPickingOriginalPhoto = !clip
        imagePicker?.allowCrop = clip
        
        if clip {
            let cropSize = CGSize(width: UIScreen.main.bounds.width, height: UIScreen.main.bounds.width)
            let cropRect = CGRect(x: 0, y: (UIScreen.main.bounds.height - cropSize.height) / 2, width: cropSize.width, height: cropSize.height)
            imagePicker?.cropRect = cropRect
        }
        
        Global_lh_Current_VC.present(imagePicker!, animated: true, completion: nil)
    }
    
    private func presentCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            print("模拟器中无法打开照相机,请在真机中使用")
            return
        }
        
        imagePickerController.sourceType = .camera
        imagePickerController.cameraDevice = .rear
        
        Global_lh_Current_VC.present(imagePickerController, animated: true, completion: nil)
    }
    
    private func presentSettingsAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消".localized(), style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "设置".localized(), style: .default, handler: { _ in
            guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else { return }
            UIApplication.shared.open(settingsURL)
        }))
        Global_lh_Current_VC.present(alert, animated: true, completion: nil)
    }
    
    // TZImagePickerControllerDelegate
    func imagePickerController(_ picker: TZImagePickerController!, didFinishPickingPhotos photos: [UIImage]!, sourceAssets assets: [Any]!, isSelectOriginalPhoto: Bool) {
        imageBlock?(photos.first!)
        imageBlock = nil
    }
    
    func tz_imagePickerControllerDidCancel(_ picker: TZImagePickerController!) {
        print("取消选择")
    }
}

