//
//  MWLottieLayoutItem.h
//  MWLottieExtension
//
//  Created by apple on 2022/4/8.
//
//  自定义布局的item模型

#import <Foundation/Foundation.h>

/// 布局位置
typedef NS_ENUM(NSUInteger, MWLottieLayoutPosition) {
    MWLottieLayoutPositionNone,        ///< 默认
    MWLottieLayoutPositionLeftTop,     ///< 左上角
    MWLottieLayoutPositionLeftBottom,  ///< 左下角
    MWLottieLayoutPositionRightTop,    ///< 右上角
    MWLottieLayoutPositionRightBottom, ///< 右下角
};

/// json锚点位置，默认在中心位置（部分json锚点可能在左上角，锚点不同会导致计算结果不同）
typedef NS_ENUM(NSUInteger, MWLottieLayoutAnchor) {
    MWLottieLayoutAnchorCenter,  ///< 默认在中心点位置
    MWLottieLayoutAnchorLeftTop, ///< 左上角位置
};


@interface MWLottieLayoutItem : NSObject

/** 布局位置 */
@property (nonatomic, assign) MWLottieLayoutPosition position;

/** json锚点位置 */
@property (nonatomic, assign) MWLottieLayoutAnchor   anchor;

/** layer偏移量 */
@property (nonatomic, assign) CGPoint      offset;

/** 替换资源后的自定义size，默认与替换前一致 */
@property (nonatomic, assign) CGSize       size;

/** 替换图片 */
@property (nonatomic, strong) UIImage      *image;

/** 替换文本 */
@property (nonatomic, copy) NSString       *text;

/** 替换文本颜色 */
@property (nonatomic, strong) UIColor      *textColor;

/** 替换文本的Font，默认与替换前一致 */
@property (nonatomic, strong) UIFont       *font;

/** 指定文本的最大字符长度，默认与替换前长度一致 */
@property (nonatomic, assign) NSUInteger   maxLength;

/** 指定文本的裁剪方式 */
@property (nonatomic, assign) NSLineBreakMode lineBreakMode;


#pragma mark - 构造方法
/// 构造自定义布局Item
+ (instancetype)itemWithPosition:(MWLottieLayoutPosition)position offset:(CGPoint)offset; 

/// 构造替换文本Item
+ (instancetype)itemWithText:(NSString *)text;

/// 构造替换图片Item
+ (instancetype)itemWithImage:(UIImage *)image;


@end



