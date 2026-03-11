//
//  UIImage+Ext.h
//  GCPublic
//
//  Created by xqh on 2022/1/18.
//

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSInteger, MWUIImageGradientType) {
    MWUIImageGradientTypeHorizontal,
    MWUIImageGradientTypeVertical,
    MWUIImageGradientTypeTopLeftToBottomRight,
    MWUIImageGradientTypeTopRightToBottomLeft,
    MWUIImageGradientTypeRadial,
};


NS_ASSUME_NONNULL_BEGIN

@interface UIImage (MWExtension)

/**
 *  判断一张图是否不存在 alpha 通道，注意 “不存在 alpha 通道” 不等价于 “不透明”。一张不透明的图有可能是存在 alpha 通道但 alpha 值为 1。
 */
- (BOOL)mwui_opaque;


/**
 创建一个渐变图片，支持线性、径向。
 @param colors 渐变的颜色，不能为空，数量必须与 locations 数量一致（除非 locations 为 nil）
 @param type 渐变的类型，可选为水平、垂直、径向、左上至右下、右上至左下
 @param locations 渐变变化的位置，数量必须与 colors 一致，值为 [0.0-1.0] 之间的 CGFloat。如果参数传 nil 则默认为 @[@0, @1]
 @param size 图片的尺寸，如果是径向渐变，宽高不相等时会变成椭圆的渐变。
 @param cornerRadius   四个角的圆角值的数组，长度必须为4，顺序分别为[左上角、左下角、右下角、右上角]
 */
+ (nullable UIImage *)mwui_imageWithGradientColors:(NSArray<UIColor *> *)colors type:(MWUIImageGradientType)type locations:(nullable NSArray<NSNumber *> *)locations size:(CGSize)size cornerRadiusArray:(nullable NSArray<NSNumber *> *)cornerRadius;


/**
 用于绘制一张图并以 UIImage 的形式返回

 @param size 要绘制的图片的 size，宽或高均不能为 0
 @param opaque 图片是否不透明，YES 表示不透明，NO 表示半透明
 @param scale 图片的倍数，0 表示取当前屏幕的倍数
 @param actionBlock 实际的图片绘制操作，在这里只管绘制就行，不用手动生成 image
 @return 返回绘制完的图片
 */
+ (nullable UIImage *)mwui_imageWithSize:(CGSize)size opaque:(BOOL)opaque scale:(CGFloat)scale actions:(void (^)(CGContextRef contextRef))actionBlock;

/**
 *  为图片加上一个border，border的路径为path
 *
 *  @param borderColor  border的颜色
 *  @param path         border的路径
 *
 *  @return 带border的UIImage
 *  @warning 注意通过`path.lineWidth`设置边框大小，同时注意路径要考虑像素对齐（`path.lineWidth / 2.0`）
 */
- (nullable UIImage *)mwui_imageWithBorderColor:(nullable UIColor *)borderColor path:(nullable UIBezierPath *)path;

/**
 *  为图片加上一个border，border的路径为borderColor、cornerRadius和borderWidth所创建的path
 *
 *  @param borderColor   border的颜色
 *  @param borderWidth    border的宽度
 *  @param cornerRadius  border的圆角
 *
 *  @param dashedLengths 一个CGFloat的数组，例如`CGFloat dashedLengths[] = {2, 4}`。如果不需要虚线，则传0即可
 *
 *  @return 带border的UIImage
 */
- (nullable UIImage *)mwui_imageWithBorderColor:(nullable UIColor *)borderColor borderWidth:(CGFloat)borderWidth cornerRadius:(CGFloat)cornerRadius dashedLengths:(nullable const CGFloat *)dashedLengths;
- (nullable UIImage *)mwui_imageWithBorderColor:(nullable UIColor *)borderColor borderWidth:(CGFloat)borderWidth cornerRadius:(CGFloat)cornerRadius;



/**
 *  图片旋转
 */
+ (UIImage *)mwui_rotateImage:(UIImage *)image withOrientation:(UIImageOrientation)orientation;


/// 根据颜色创建图片
/// @param color 图片颜色
/// @param size 图片大小
+ (UIImage *)mwui_imageWithColor:(UIColor *)color size:(CGSize)size;

/// 根据颜色、圆角创建图片
/// @param color 图片颜色
/// @param size 图片大小
/// @param corners 四个角的圆角值的数组，长度必须为4，顺序分别为[左上角、左下角、右下角、右上角]
+ (UIImage *)mwui_imageWithColor:(UIColor *)color size:(CGSize)size cornerRadius:(NSArray *)corners;


- (NSData *)compressQualityWithMaxLength:(NSInteger)maxLength;


- (UIImage *)mwui_imageWithColor:(UIColor *)color;
@end

NS_ASSUME_NONNULL_END
