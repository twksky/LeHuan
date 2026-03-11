//
//  MWAlerterView.h
//  MWAlerter
//
//  Created by apple on 2022/4/22.
//
//  基类

#import <UIKit/UIKit.h>
#import "MWAlerter.h"
#import "MWAlerterStyle.h"
#import "MWAlerterSupplementItem.h"
#import "MWAlerterProtocol.h"

@interface MWAlerterView : UIView {
    UILabel *_titleLb;
    UILabel *_msgLb;
    UIButton *_leftBtn;
    UIButton *_rightBtn;
    UIImageView *_imageView;
    MWAlerterStyle *_style;
}

/// 初始化
- (instancetype)initWithMaker:(MWAlerterMaker *)maker;

/** maker */
@property (nonatomic, weak) MWAlerterMaker         *maker;

/** style */
@property (nonatomic, strong) MWAlerterStyle       *style;

/** title */
@property (nonatomic, strong) UILabel              *titleLb;

/** message */
@property (nonatomic, strong) UILabel              *msgLb;

/** 左按钮 -- 默认按钮 */
@property (nonatomic, strong) UIButton             *leftBtn;

/** 右按钮 */
@property (nonatomic, strong) UIButton             *rightBtn;

/** 图片 */
@property (nonatomic, strong) UIImageView          *imageView;

/// 更新
- (void)update;

/// 计算自定义视图的frame
- (CGRect)frameForSupplement:(MWAlerterSupplementItem *)item y:(CGFloat)y width:(CGFloat)width;

@end



