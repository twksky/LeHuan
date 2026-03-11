//
//  GCAirDropFloatView.h
//  GCIM
//
//  Created by alfie on 2022/3/25.
//
//  空投队列浮窗

#import <UIKit/UIKit.h>

@class QX9_GCAirDropFloatView_MY7;

@protocol GCAirDropFloatViewDelegate <NSObject>

/// 点击浮窗事件
- (void)tapActionOnAirDropFloatView:(QX9_GCAirDropFloatView_MY7 *)airDropFloatView;

@end

@interface QX9_GCAirDropFloatView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCAirDropFloatViewDelegate>  delegate;

/// 绑定数据
- (void)attachData:(id)data;

/// 更新倒计时
- (void)updateRemainingTime:(int64_t)remainingTime;

@end



