//
//  GCMomentSyncCenter.m
//  Pods
//
//  Created by HuanZheng on 2022/2/21.
//

#import "TCYGCMomentSyncCenter.h"
#import "TCYGCMomentBaseCellItem.h"

@interface TCYGCMomentSyncCenter ()
@property (nonatomic, strong) NSMutableDictionary *observersDict;
@end

@implementation TCYGCMomentSyncCenter

/// 单例
+ (nonnull GCMomentSyncCenter *)shareInstance {
    static dispatch_once_t once;
    static GCMomentSyncCenter *instance;
    dispatch_once(&once, ^{
        instance = [[GCMomentSyncCenter alloc] init];
        instance.observersDict = [NSMutableDictionary dictionary];
    });
    return instance;
}

/// 注册数据改变监听
/// @param observer 观察者
/// @param changeHandler 数据改变回调
- (void)registerObserver:(id)observer changeHandler:(GCMomentSyncChangeHandler)changeHandler {
    NSString *key = [NSString stringWithFormat:@"%p", observer];
    [self.observersDict setObject:changeHandler forKey:key];
}

/// 通知动态数据改变
/// @param event 类型
/// @param uid 一般使用动态id
/// @param num 数量
/// @param state 状态
- (void)notifyChangeWithEvent:(GCMomentSyncEvent)event uid:(int64_t)uid num:(NSUInteger)num state:(BOOL)state {
    [self.observersDict enumerateKeysAndObjectsUsingBlock:^(id  _Nonnull key, id  _Nonnull obj, BOOL * _Nonnull stop) {
        GCMomentSyncChangeHandler changeHandler = (GCMomentSyncChangeHandler)obj;
        changeHandler(event, uid, num, state);
    }];
}

/// 移除观察
- (void)removeObserver:(id)observer {
    NSString *key = [NSString stringWithFormat:@"%p", observer];
    [self.observersDict removeObjectForKey:key];
}

@end
