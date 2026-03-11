//
//  GCRealAuthingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/2/17.
//
// 认证中页面

#import "QX9_GCRealAuthingViewController_MY7.h"

@interface QX9_GCRealAuthingViewController_MY7 ()<UINavigationControllerDelegate,UIImagePickerControllerDelegate,QX9_GCRealAuthingCameraOverlayViewDelegate_MY7>

@property (nonatomic, strong) QX9_GCRealAuthingCameraOverlayView_MY7 *customOverlayView;
@property (nonatomic, strong) UIImage  *shotImage;///< 拍摄的照片

@end

@implementation QX9_GCRealAuthingViewController_MY7

#pragma mark -
#pragma mark - ♻️ Lifecycle
- (instancetype)init {
    if (self = [super init]) {
        self.sourceType = UIImagePickerControllerSourceTypeCamera;
        self.delegate = self;
        self.showsCameraControls = NO;
        self.cameraOverlayView = self.customOverlayView;
        if (self.customOverlayView.usedDeviceType == 0) {
            self.cameraDevice = UIImagePickerControllerCameraDeviceRear;
        } else {
            self.cameraDevice = UIImagePickerControllerCameraDeviceFront;
        }
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    
    CGSize  previewSize = self.customOverlayView.preview.bounds.size;
    CGFloat offsety = 0.0;
    CGFloat scale = 1.0;
    if ((previewSize.height / previewSize.width) > (4.0 / 3.0)) {
        scale = 3.0 * previewSize.height / (4.0 * UIScreen.mainScreen.bounds.size.width);
        offsety = previewSize.height * (scale - 1) * 0.5;
    } else {
        
    }
    self.cameraViewTransform = CGAffineTransformMakeTranslation(0, CGRectGetMinY(self.customOverlayView.preview.frame) + offsety);
    self.cameraViewTransform = CGAffineTransformScale(self.cameraViewTransform, scale, scale);
}

#pragma mark -
/// 范例图片
/// @param image 图片
- (void)setSampleImg:(UIImage *)image {
    self.customOverlayView.sampleImgV.image = image;
}
#pragma mark - 💤 LazyLoad
- (QX9_GCRealAuthingCameraOverlayView_MY7 *)customOverlayView {
    if (!_customOverlayView) {
        _customOverlayView = [[QX9_GCRealAuthingCameraOverlayView_MY7 alloc] initWithFrame:UIScreen.mainScreen.bounds];
        _customOverlayView.delegate = self;
        _customOverlayView.usedDeviceType = 1;
    }
    return _customOverlayView;
}

#pragma mark -
#pragma mark - 🔨 CustomMethod
- (UIImage *)snapshotImageInView:(UIView *)view afterScreenUpdates:(BOOL)afterUpdates {
    if (![view respondsToSelector:@selector(drawViewHierarchyInRect:afterScreenUpdates:)]) {
        UIGraphicsBeginImageContextWithOptions(view.bounds.size, view.opaque, 0);
        [view.layer renderInContext:UIGraphicsGetCurrentContext()];
        UIImage *snap = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
        return snap;
    }
    UIGraphicsBeginImageContextWithOptions(view.bounds.size, view.opaque, 0);
    [view drawViewHierarchyInRect:view.bounds afterScreenUpdates:afterUpdates];
    UIImage *snap = UIGraphicsGetImageFromCurrentImageContext();
    UIGraphicsEndImageContext();
    return snap;
}

#pragma mark -
#pragma mark - 🎬 ActionMethod


#pragma mark -
#pragma mark - ⛓ DelegateMethod
#pragma mark   UIImagePickerControllerDelegate
- (void)imagePickerController:(UIImagePickerController *)picker didFinishPickingMediaWithInfo:(NSDictionary<NSString *,id> *)info {
    if (self.isEditing) {
        //获得编辑后的图片
        UIImage *editedImage = (UIImage *)info[UIImagePickerControllerEditedImage];
        self.customOverlayView.preview.image = [self fixOrientation:editedImage];;
    } else {
        //获取照片的原图
        UIImage *originalImage = (UIImage *)info[UIImagePickerControllerOriginalImage];
        self.shotImage = [self fixOrientation:originalImage];
        self.customOverlayView.preview.image = [self fixOrientation:originalImage];;
    }
    
}

- (void)imagePickerControllerDidCancel:(UIImagePickerController *)picker {
    [picker dismissViewControllerAnimated:NO completion:nil];
}

#pragma mark   CustomWatermarkCameraOverlayViewDelegate
- (void)action_cancel {
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)action_shoot  {
    [self takePicture];
}

- (void)action_use    {
    UIImage *image = [self snapshotImageInView:self.customOverlayView.preview afterScreenUpdates:YES];
    self.shot(image);
    
    [self dismissViewControllerAnimated:YES completion:nil];
}

- (void)action_switch {
    if (self.customOverlayView.usedDeviceType == 0) {
        self.cameraDevice = UIImagePickerControllerCameraDeviceRear;
    } else {
        self.cameraDevice = UIImagePickerControllerCameraDeviceFront;
    }
}

#pragma mark -
#pragma mark - 🌏 NetworkMethod



#pragma mark -
#pragma mark - 👁 OtherMethod
// 判断图片是否翻转
/// 修正图片转向
- (UIImage *)fixOrientation:(UIImage *)aImage {

   
    
    UIImageOrientation imageOrientation = aImage.imageOrientation;
    
    // No-op if the orientation is already correct
    if (imageOrientation == UIImageOrientationUp)
        return aImage;
    
    // We need to calculate the proper transformation to make the image upright.
    // We do it in 2 steps: Rotate if Left/Right/Down, and then flip if Mirrored.
    CGAffineTransform transform = CGAffineTransformIdentity;
    
    switch (imageOrientation) {
        case UIImageOrientationDown:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.width, aImage.size.height);
            transform = CGAffineTransformRotate(transform, M_PI);
            break;
            
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.width, 0);
            transform = CGAffineTransformRotate(transform, M_PI_2);
            break;
            
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, 0, aImage.size.height);
            transform = CGAffineTransformRotate(transform, -M_PI_2);
            break;
        default:
            break;
    }
    
    switch (imageOrientation) {
        case UIImageOrientationUpMirrored:
        case UIImageOrientationDownMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.width, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
            
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRightMirrored:
            transform = CGAffineTransformTranslate(transform, aImage.size.height, 0);
            transform = CGAffineTransformScale(transform, -1, 1);
            break;
        default:
            break;
    }
    
    // Now we draw the underlying CGImage into a new context, applying the transform
    // calculated above.
    CGContextRef ctx = CGBitmapContextCreate(NULL, aImage.size.width, aImage.size.height,
                                             CGImageGetBitsPerComponent(aImage.CGImage), 0,
                                             CGImageGetColorSpace(aImage.CGImage),
                                             CGImageGetBitmapInfo(aImage.CGImage));
    CGContextConcatCTM(ctx, transform);
    switch (imageOrientation) {
        case UIImageOrientationLeft:
        case UIImageOrientationLeftMirrored:
        case UIImageOrientationRight:
        case UIImageOrientationRightMirrored:
            // Grr...
            CGContextDrawImage(ctx, CGRectMake(0,0,aImage.size.height,aImage.size.width), aImage.CGImage);
            break;
            
        default:
            CGContextDrawImage(ctx, CGRectMake(0,0,aImage.size.width,aImage.size.height), aImage.CGImage);
            break;
    }
    
    // And now we just create a new UIImage from the drawing context
    CGImageRef cgimg = CGBitmapContextCreateImage(ctx);
    UIImage *img = [UIImage imageWithCGImage:cgimg];
    CGContextRelease(ctx);
    CGImageRelease(cgimg);
    
    //后摄
    if (self.cameraDevice == UIImagePickerControllerCameraDeviceRear) {
        return img;
    }
    //正常情况的镜面翻转 前摄
    UIImage *flipImage = [UIImage imageWithCGImage:img.CGImage scale:img.scale orientation:UIImageOrientationUpMirrored];
    
    return flipImage;
}

@end

