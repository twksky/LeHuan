//
//  GCShitiGiftReceiveTostViewQueueManager.h
//  GCGift
//
//  Created by twksky on 2025/11/10.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "TCYGCGiftModel.h"

NS_ASSUME_NONNULL_BEGIN

extern NSDictionary<NSString *,NSMutableArray<GCGiftModel *> *> *Glob_ShititostDic;

@class GCShitiGiftReceiveTostView;
@class GCGiftModel;

/// 礼物接收提示视图队列管理器
/// 确保同一时间只显示一个视图，其他视图排队等待
@interface GCShitiGiftReceiveTostViewQueueManager : NSObject

/// 单例
+ (instancetype)sharedManager;

/// 添加视图到队列并显示（如果当前没有显示的视图）
/// @param toastView 要显示的视图
/// @param superView 父视图
- (void)enqueueAndShowToastView:(GCShitiGiftReceiveTostView *)toastView inView:(UIView *)superView;

/// 通知管理器当前视图已关闭，可以显示下一个
- (void)notifyCurrentViewDismissed;

/// 清空队列
- (void)clearQueue;

@end

NS_ASSUME_NONNULL_END



