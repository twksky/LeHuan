//
//  UIImage+Extension.h
//  GCPublic
//
//  Created by mac on 2022/9/5.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIImage (Extension)

/**
 *  将UIColor变换为UIImage
 */
+ (instancetype)gc_imageWithColor:(UIColor *)color size:(CGSize)size;
/**
 *  返回一张自由设置尺寸的图片
 */
+ (instancetype)resizedImage:(UIImage*)image size:(CGSize)size;

/**
 *  生成二维码
 */
+ (UIImage *)generateWithLogoQRCodeData:(NSString *)data;

/**
 *截取视图截图
 **/
+ (UIImage *)captureScreenWithView:(UIView *)view;


- (UIImage *)imageRotateWithIndegree:(CGFloat)indegree;

@end

NS_ASSUME_NONNULL_END
