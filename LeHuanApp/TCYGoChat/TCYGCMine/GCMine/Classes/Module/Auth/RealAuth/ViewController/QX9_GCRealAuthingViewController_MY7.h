//
//  GCRealAuthingViewController.h
//  GCMine
//
//  Created by Yufei on 2022/2/17.
//

#import <UIKit/UIKit.h>
#import "QX9_GCRealAuthingCameraOverlayView_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRealAuthingViewController_MY7 : UIImagePickerController

/**拍摄后获取到带水印的照片*/
@property (nonatomic,  copy ) void(^shot)(UIImage *image);

/// 范例图片
/// @param image 图片
- (void)setSampleImg:(UIImage *)image;

@end

NS_ASSUME_NONNULL_END
