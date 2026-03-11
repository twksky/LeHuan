//
//  GCMomentSyncCenter.h
//  Pods
//
//  Created by HuanZheng on 2022/2/21.
//
// 动态数据同步中心

#import <Foundation/Foundation.h>
#import "GCMomentDefines.h"

//数据改变回调
typedef void(^GCMomentSyncChangeHandler)(GCMomentSyncEvent event,int64_t uid, NSUInteger num, BOOL state);

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCMomentSyncCenter : NSObject

/// 单例
+ (nonnull GCMomentSyncCenter *)shareInstance;

/// 注册数据改变监听
/// @param observer 观察者
/// @param changeHandler 数据改变回调
- (void)registerObserver:(id)observer changeHandler:(GCMomentSyncChangeHandler)changeHandler;

/// 通知动态数据改变
/// @param event 类型
/// @param uid 一般使用动态id
/// @param num 数量
/// @param state 状态
- (void)notifyChangeWithEvent:(GCMomentSyncEvent)event uid:(int64_t)uid num:(NSUInteger)num state:(BOOL)state;

/// 移除观察
- (void)removeObserver:(id)observer;

@end

NS_ASSUME_NONNULL_END
