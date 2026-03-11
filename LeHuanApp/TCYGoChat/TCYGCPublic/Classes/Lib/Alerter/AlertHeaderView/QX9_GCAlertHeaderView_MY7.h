//
//  GCAlertHeaderView.h
//  GCPublic-GCPublic
//
//  Created by alfie on 2022/6/8.
//
//  弹窗头部视图

#import <UIKit/UIKit.h>

@class QX9_GCAlertHeaderView_MY7;

typedef void(^GCAlertHeaderViewBlock)(QX9_GCAlertHeaderView_MY7 *headerView);

@interface QX9_GCAlertHeaderView_MY7 : UIView

/// 构造方法
- (instancetype)initWithBackgroundImage:(UIImage *)backgroundImage btnImae:(UIImage *)btnImage btnAction:(GCAlertHeaderViewBlock)btnAction;

@end


