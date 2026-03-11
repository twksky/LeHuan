//
//  MWAlerterProtocol.h
//  MWAlerter
//
//  Created by apple on 2022/1/22.
//
//  事件代理

#import <UIKit/UIKit.h>

@class MWAlerterSupplementItem;

@protocol MWAlerterProtocol <NSObject>

/// 点击左边按钮
- (void)leftBtnActionOnAlertView:(UIView *)alertView;

/// 点击右边按钮
- (void)rightBtnActionOnAlertView:(UIView *)alertView;

/// 点击底部按钮
- (void)bottomBtnActionOnAlertView:(UIView *)alertView;

/// 点击X按钮
- (void)dismissBtnActionOnAlertView:(UIView *)alertView;

/// 点击Supplement
- (void)supplementActionOnAlertView:(UIView *)alertView item:(MWAlerterSupplementItem *)item;

/// 选中Item
- (void)alertView:(UIView *)alertView didSelectItemAtIndex:(NSInteger)index;

@end


