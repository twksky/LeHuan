//
//  MWPageControl.h
//  MWUIKit
//
//  Created by apple on 2022/7/29.
//
//  进度指示器

#import <UIKit/UIKit.h>

typedef NS_ENUM(NSUInteger, MWPageControlStyle) {
    MWPageControlStyleScrollBar, ///< 滚动条样式
};


@interface MWPageControl : UIView

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new  NS_UNAVAILABLE;

/// 构造方法
+ (instancetype)pageControlWithStyle:(MWPageControlStyle)style;

/** 总的数量 */
@property (nonatomic, assign) int64_t            count;

/** 当前选中的index，默认0 */
@property (nonatomic, assign) int64_t            index;

/** 未选中颜色，默认白色0.4透明 */
@property (nonatomic, strong) UIColor            *color;

/** 选中颜色，默认白色 */
@property (nonatomic, strong) UIColor            *selectedColor;

/** 圆角，默认1 */
@property (nonatomic, assign) CGFloat            cornerRadius;

/// 样式
- (MWPageControlStyle)style;

@end






