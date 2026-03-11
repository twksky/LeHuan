//
//  UIView+MWExtension.h
//  MWUIKit
//
//  Created by apple on 2022/1/10.
//

#import <UIKit/UIKit.h>

@interface UIView (MWExtension)

/// 获取View所在的控制器
- (UIViewController *)viewController;

/// 切圆角
- (void)roundCornerRadius:(CGFloat)radius borderWidth:(CGFloat)borderWidth borderColor:(UIColor *)borderColor;

/// 切圆角，四个角可不同值
/// @param cornerRadius  圆角大小的数字，长度必须为4，顺序分别为[左上角、左下角、右下角、右上角]
- (void)roundCornerRadius:(NSArray *)cornerRadius;

#pragma mark - Frame
@property (nonatomic, assign) CGFloat x;
@property (nonatomic, assign) CGFloat y;
@property (nonatomic, assign) CGFloat top;
@property (nonatomic, assign) CGFloat left;
@property (nonatomic, assign) CGFloat bottom;
@property (nonatomic, assign) CGFloat right;
@property (nonatomic, assign) CGFloat centerX;
@property (nonatomic, assign) CGFloat centerY;
@property (nonatomic, assign) CGPoint origin;
@property (nonatomic, assign) CGFloat width;
@property (nonatomic, assign) CGFloat height;
@property (nonatomic, assign) CGSize size;
- (CGFloat)maxX;
- (CGFloat)midX;
- (CGFloat)minX;
- (CGFloat)maxY;
- (CGFloat)midY;
- (CGFloat)minY;


#pragma mark - 链式调用
- (instancetype)makeFrame:(CGRect)frame;
- (instancetype)makeBackgroundColor:(UIColor *)backgroundColor;
- (instancetype)makeTag:(NSInteger)tag;
- (instancetype)makeUserInteractionEnabled:(BOOL)enable;
- (instancetype)makeContentMode:(UIViewContentMode)mode;


/// 类唯一标识
+ (NSString *)viewIdentifier;
@end







