//
//  MWAlerterStyle.h
//  MWAlerter
//
//  Created by alfie on 2022/1/20.
//
//  弹窗样式模型类

#import <Foundation/Foundation.h>
#import "MWAlerterDefines.h"

@interface MWAlerterStyle : NSObject

#pragma mark - 通用配置
/** 手势交互方式 */
@property (nonatomic, assign) MWAlerterInteractiveOptions interactiveOptions;

/** 弹出方式，弹出自定义视图时才有效 */
@property (nonatomic, assign) MWAlerterOption alerterOption;

/** 容器背景颜色，默认 黑色+0.6透明度 */
@property (nonatomic, strong) UIColor      *backgroundColor;

/** 内容背景颜色，默认白色 */
@property (nonatomic, strong) UIColor      *contentBackgroundColor;

/** 圆角，默认16 */
@property (nonatomic, assign) CGFloat      cornerRadius;

/** 容器的外间距 */
@property (nonatomic, assign) UIEdgeInsets margin;

/** 容器的偏移量 */
@property (nonatomic, assign) CGPoint      offset;

/** 内容的外间距（标题与副标题 距离容器的间距） */
@property (nonatomic, assign) UIEdgeInsets contentMargin;

/** 动画时长，默认0.25 */
@property (nonatomic, assign) float        animationDuration;

/** 自定义视图 */
@property (nonatomic, strong) UIView       *customView;


#pragma mark - 头部配置
/** 弹窗的自定义头部视图 */
@property (nonatomic, strong) UIView       *headerView;

/** headerView圆角，默认16 */
@property (nonatomic, assign) CGFloat      headerCornerRadius;

/** headerView的偏移，默认0,0 */
@property (nonatomic, assign) CGPoint      headerOffset;


#pragma mark - 图片配置

/** 图片 */
@property (nonatomic, strong) UIImage      *image;

/** 自定义图片Size，默认为 image.size */
@property (nonatomic, assign) CGSize       imageSize;

/** 图片与顶部的间距，默认32，需要扣除ContentMargin */
@property (nonatomic, assign) CGFloat      image_space_top;

/** 图片与标题的间距，默认18 */
@property (nonatomic, assign) CGFloat      image_space_title;


#pragma mark - 标题/副标题配置
/** 标题，支持NSString，NSAttributeString */
@property (nonatomic, strong) id              title;

/** 标题文本对齐方式 */
@property (nonatomic, assign) NSTextAlignment titleAlignment;

/** 标题颜色 */
@property (nonatomic, strong) UIColor         *titleColor;

/** 标题字体 */
@property (nonatomic, strong) UIFont          *titleFont;

/** 标题与副标题的间距，默认18 */
@property (nonatomic, assign) CGFloat         title_space_msg;

/** 副标题，支持NSString，NSAttributeString */
@property (nonatomic, strong) id              msg;

/** 副标题文本对齐方式 */
@property (nonatomic, assign) NSTextAlignment msgAlignment;

/** 副标题颜色 */
@property (nonatomic, strong) UIColor         *msgColor;

/** 副标题字体 */
@property (nonatomic, strong) UIFont          *msgFont;


#pragma mark - 左右/上下按钮配置
/** 按钮排列，默认水平排列 */
@property (nonatomic, assign) MWAlerterBtnConstraintAxis  btnAxis;

/** 按钮的宽度，默认自适应 */
@property (nonatomic, assign) CGFloat         btn_W;

/** 按钮的高度，默认44 */
@property (nonatomic, assign) CGFloat         btn_H;

/** 按钮的间距，默认0 */
@property (nonatomic, assign) CGFloat         btn_space;

/** 按钮与上一个视图的间距，默认20 */
@property (nonatomic, assign) CGFloat         btn_top;

/** 左按钮标题，支持NSString，NSAttributeString, UIImage */
@property (nonatomic, strong) id              leftTitle;

/** 左按钮背景颜色 */
@property (nonatomic, strong) UIColor         *leftBackgroundColor;

/** 左按钮圆角，默认0 */
@property (nonatomic, assign) CGFloat         leftCornerRadius;

/** 左按钮标题颜色 */
@property (nonatomic, strong) UIColor         *leftTitleColor;

/** 左按钮标题字体 */
@property (nonatomic, strong) UIFont          *leftTitleFont;

/** 左按钮回调 */
@property (nonatomic, copy) MWAlerterHandler  leftAction;

/** 右按钮标题，支持NSString，NSAttributeString, UIImage */
@property (nonatomic, strong) id              rightTitle;

/** 右按钮背景颜色 */
@property (nonatomic, strong) UIColor         *rightBackgroundColor;

/** 右按钮圆角，默认0 */
@property (nonatomic, assign) CGFloat         rightCornerRadius;

/** 右按钮标题颜色 */
@property (nonatomic, strong) UIColor         *rightTitleColor;

/** 右按钮标题字体 */
@property (nonatomic, strong) UIFont          *rightTitleFont;

/** 右按钮回调 */
@property (nonatomic, copy) MWAlerterHandler  rightAction;


#pragma mark - 底部按钮配置
/** 底部按钮高度，默认50 */
@property (nonatomic, assign) CGFloat         bottomBtn_H;

/** 底部按钮圆角，默认0 */
@property (nonatomic, assign) CGFloat         bottomBtnCornerRadius;

/** 底部按钮标题，支持NSString，NSAttributeString，默认@"取消" */
@property (nonatomic, strong) id              bottomTitle;

/** 底部按钮背景颜色 */
@property (nonatomic, strong) UIColor         *bottomBackgroundColor;

/** 底部按钮标题颜色 */
@property (nonatomic, strong) UIColor         *bottomTitleColor;

/** 底部按钮标题字体 */
@property (nonatomic, strong) UIFont          *bottomTitleFont;

/** 底部按钮回调，默认点击后隐藏弹窗 */
@property (nonatomic, copy) MWAlerterHandler  bottomAction;


#pragma mark - 底部弹窗Item配置
/** 弹出内容，支持数组(@[NSString *], @[NSAttributeString *])，或自定义的UIView */
@property (nonatomic, strong) id              items;

/** item颜色，items为NSString数组时有效 */
@property (nonatomic, strong) UIColor         *itemColor;

/** item字体，items为NSString数组时有效 */
@property (nonatomic, strong) UIFont          *itemFont;

/** item的高度，默认52 */
@property (nonatomic, assign) CGFloat         item_H;

/** item容器的外间距 */
@property (nonatomic, assign) UIEdgeInsets    itemMargin;

/** 点击item的回调，items为数组时有效 */
@property (nonatomic, strong) MWAlerterSelectedItemHandler itemAction;


#pragma mark - X按钮配置
/** X按钮的图片 */
@property (nonatomic, strong) UIImage      *dismissImage;

/** X按钮 */
@property (nonatomic, assign) MWAlerterDismissBtnStyle  dismissBtnStyle;


#pragma mark - 控制器弹窗
/** 记录子控制器 */
@property (nonatomic, weak) UIViewController  *childVc;

/** 记录父控制器 */
@property (nonatomic, weak) UIViewController  *parentVc;

@end




