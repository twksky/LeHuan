//
//  MWScrollLabel.h
//  MWUIKit
//
//  Created by apple on 2022/6/30.
//
//  跑马灯文字效果控件

#import <UIKit/UIKit.h>

@class MWScrollLabel, MWScrollLabelItem;

@protocol MWScrollLabelDelegate <NSObject>

/// 必须实现， 返回item的数量
- (NSInteger)numberOfItemsInScrollLabel:(MWScrollLabel *)scrollLabel;

/// 构造item数据源
- (MWScrollLabelItem *)scrollLabel:(MWScrollLabel *)scrollLabel itemForScrollAtIndex:(NSInteger)index;

@end


@interface MWScrollLabel : UIView

/** 代理 */
@property (nonatomic, weak) id <MWScrollLabelDelegate> delegate;

/** 默认文字颜色 */
@property (nonatomic, strong) UIColor   *textColor;

/** 默认字体 */
@property (nonatomic, strong) UIFont    *font;

/** 背景图片 */
@property (nonatomic, strong) UIImage   *image;

/** 文字缩进 */
@property (nonatomic, assign) UIEdgeInsets  insets;

/** 文字间的间隔，默认50 */
@property (nonatomic, assign) CGFloat  space;

/// 开始轮播文字
- (void)scrollTexts:(NSArray <NSString *> *)texts;

/// 开始轮播，使用代理数据源
- (void)startScroll;

/// 停止播放
- (void)endScroll;

@end




@interface MWScrollLabelItem : UIView

/** 文字颜色 */
@property (nonatomic, strong) UIColor   *textColor;

/** 字体 */
@property (nonatomic, strong) UIFont    *font;

/** 文本 */
@property (nonatomic, copy) NSString    *text;

@property (nonatomic, strong)NSAttributedString *asText;

@end


