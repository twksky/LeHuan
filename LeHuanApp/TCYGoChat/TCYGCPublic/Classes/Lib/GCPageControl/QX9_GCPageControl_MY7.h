//
//  GCPageControl.h
//  Pods
//
//  Created by HuanZheng on 2022/3/29.
//
// 页面指示器

#import <UIKit/UIKit.h>

/// 对齐方式
typedef NS_ENUM(NSUInteger, GCPageControlAlignment) {
    GCPageControlAlignmentCenter, //居中
    GCPageControlAlignmentRight,  //居右
    GCPageControlAlignmentLeft,  //居左
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCPageControl_MY7 : UIView
/// 点大小 默认（3，3）
@property (nonatomic, assign) CGSize dotSize;
/// 点间距 默认为 5
@property (nonatomic, assign) CGFloat padding;
/// 总页数
@property (nonatomic, assign) NSInteger numberOfPages;
///当前页码
@property (nonatomic, assign) NSInteger currentPage;
/// 只有一个页是否需要隐藏
@property (nonatomic) BOOL hidesForSinglePage;
/// 默认颜色
@property (nullable, nonatomic, strong) UIColor *pageIndicatorTintColor;
/// 选中颜色
@property (nullable, nonatomic, strong) UIColor *currentPageIndicatorTintColor;
/// 是否使用自定义图片
@property (nonatomic, assign) BOOL useImage;
/// 圆点图片
@property (nonatomic, strong) UIImage *dotImage;
/// 当前圆点图片
@property (nonatomic, strong) UIImage *currentDotImage;
/// 对齐方式
@property (nonatomic, assign) GCPageControlAlignment alignment;
@end

NS_ASSUME_NONNULL_END
