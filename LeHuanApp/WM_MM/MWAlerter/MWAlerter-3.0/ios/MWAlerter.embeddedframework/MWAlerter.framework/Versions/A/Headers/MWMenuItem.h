//
//  MWMenuItem.h
//  MWAlerter
//
//  Created by alfie on 2020/12/24.
//
//  菜单弹窗item

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>

/// 布局方式
typedef NS_ENUM(NSUInteger, MWMenuLayoutStyle) {
    MWMenuLayoutStyleImageTop,    ///< 图片在上，文字在下
    MWMenuLayoutStyleImageLeft,   ///< 图片在左，文字在右
    MWMenuLayoutStyleImageBottom, ///< 图片在下，文字在上
    MWMenuLayoutStyleImageRight,  ///< 图片在右，文字在左
};

/// 箭头朝向
typedef NS_ENUM(NSUInteger, MWMenuArrowDirection) {
    MWMenuArrowDirectionAutomatic, ///< 默认，自动根据锚点计算
    MWMenuArrowDirectionTop,       ///< 朝上
    MWMenuArrowDirectionBottom,    ///< 朝下
};


@interface MWMenuItem : NSObject

/** 标题 */
@property (nonatomic, strong) id               title;

/** 子标题 */
@property (nonatomic, strong) id               subTitle;

/** 图片 */
@property (nonatomic, strong) id               image;

/** target */
@property (nonatomic, weak) id                 target;

/** sel */
@property (nonatomic, assign) SEL              selector;

/** userInfo，自定义参数 */
@property (nonatomic, strong) id               userInfo;

/** itemSize */
@property (nonatomic, assign) CGSize           itemSize;

/**
 * @brief 构造方法
 *
 * @param title 标题，支持NSString，NSAttributeString
 * @param image 图片，支持UIImage，NSString，NSData
 * @param target 点击回调对象
 * @param selector 点击回调方法
 * @param userInfo 点击回调的自定义参数
 */
+ (instancetype)itemWithTitle:(id)title image:(id)image target:(id)target selector:(SEL)selector userInfo:(id)userInfo;

/**
 * @brief 构造方法
 *
 * @param image 图片，支持UIImage，NSString，NSData
 * @param title 标题，支持NSString，NSAttributeString
 * @param subTitle 子标题，支持NSString，NSAttributeString
 */
+ (instancetype)itemWithImage:(id)image title:(id)title subTitle:(id)subTitle;

/// 获取展示的图片
- (UIImage *)displayImage;

@end


@interface MWMenuStyle : NSObject

/** 显示时长，默认0，显示到用户触摸或手动隐藏 */
@property (nonatomic, assign) NSTimeInterval    duration;

/** 背景颜色，默认黑色，透明度0.6 */
@property (nonatomic, strong) UIColor           *backgroundColor;

/** 字体颜色，默认白色 */
@property (nonatomic, strong) UIColor           *textColor;

/** 字体大小，默认10号系统字体 */
@property (nonatomic, strong) UIFont            *font;

/** 是否响应视图外部的触摸事件，默认NO */
@property (nonatomic, assign) BOOL                 responseEventOutside;

/** 布局方式，默认图片在上，文字在下 */
@property (nonatomic, assign) MWMenuLayoutStyle    layoutStyle;

/** 箭头朝向，默认自动根据锚点计算 */
@property (nonatomic, assign) MWMenuArrowDirection arrowDirection;

/** 容器的大小，默认自适应 */
@property (nonatomic, assign) CGSize               contentSize;

/** 容器的内间距，默认0 */
@property (nonatomic, assign) UIEdgeInsets         contentInsets;

/** item内容的内间距，默认5，5，5，5 */
@property (nonatomic, assign) UIEdgeInsets         itemInsets;

/** item大小，默认自适应大小 */
@property (nonatomic, assign) CGSize               itemSize;

/** 图片大小，默认自适应图片大小 */
@property (nonatomic, assign) CGSize               imageSize;

/** 偏移量，为了防止视图被用户的手指遮挡，默认会在锚点的基础上进行0，30的纵向偏移 */
@property (nonatomic, assign) CGPoint              offset;

/** 图片和文字的间距，默认5 */
@property (nonatomic, assign) CGFloat              image_space_title;

/** item之间的距离，默认0 */
@property (nonatomic, assign) CGFloat              itemSpacing;

/** 边框的圆角，默认16 */
@property (nonatomic, assign) CGFloat              cornerRadius;

/** 箭头的大小，默认8 */
@property (nonatomic, assign) CGFloat              arrowSize;

/** 箭头的修正偏移量，默认-3 */
@property (nonatomic, assign) CGFloat              arrowOffset;

/** item分割线的内间距，默认5 */
@property (nonatomic, assign) CGFloat              lineInsets;

/** item分割线的颜色，默认白色 */
@property (nonatomic, strong) UIColor              *lineColor;

/** 设置锚点的缩进值，默认(88, 0, 40, 0) */
@property (nonatomic, assign) UIEdgeInsets         anchorPointInsets;

/** 背景图片 */
@property (nonatomic, strong) UIImage              *backgroundImage;

/** 背景图片原始的箭头方向，默认朝下 MMAlerter会根据箭头方向对图片进行镜像处理 */
@property (nonatomic, assign) MWMenuArrowDirection backgroundImageDirection;

@end

