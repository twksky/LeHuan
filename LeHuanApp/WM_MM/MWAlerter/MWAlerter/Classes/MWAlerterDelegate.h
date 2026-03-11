//
//  MWAlerterDelegate.h
//  MWAlerter
//
//  Created by apple on 2022/1/20.
//
//  MWAlerter协议，用于配置全局统一样式

#import <Foundation/Foundation.h>

@class MWAlerterMaker;

@protocol MWAlerterDelegate <NSObject>

/// 配置MWAlerter的默认样式
+ (void)makeDefaultAlerterStyle:(MWAlerterStyle *)style forAlerterType:(MWAlerterType)alerterType;

/// 即将弹出弹窗，可以在这里拦截Style进行统一处理逻辑
+ (void)willAlertMaker:(MWAlerterMaker *)maker;

/// 设置弹窗的默认父视图，如果不实现，默认父视图为window
+ (UIView *)defaultSuperViewForAlertMaker:(MWAlerterMaker *)maker;


@end




