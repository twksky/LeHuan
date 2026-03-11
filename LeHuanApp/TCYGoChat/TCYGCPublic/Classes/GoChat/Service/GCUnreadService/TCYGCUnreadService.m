//
//  GCUnreadService.m
//  Pods
//
//  Created by HuanZheng on 2022/3/2.
//

#import "TCYGCUnreadService.h"
#import "GCUnreadConfig.h"
#import "MWCache+MemoryAndDisk.h"
#import "NSObject+YYModel.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface TCYGCUnreadService ()
//配置
@property (nonatomic, strong) GCUnreadConfig *config;
@end

@implementation TCYGCUnreadService

/// 单例
+ (nonnull GCUnreadService *)shareInstance {
    static dispatch_once_t once;
    static GCUnreadService *instance;
    dispatch_once(&once, ^{
        instance = [[GCUnreadService alloc] init];
        instance.config = [[GCUnreadConfig alloc] init];
        [instance.config registerNodes];
        [[NSNotificationCenter defaultCenter] addObserver:instance selector:@selector(cleanAllRedDot) name:GCNotification_Logout object:nil];
    });
    return instance;
}

/// 刷新节点
/// @param businessType 业务类型
/// @param badgeType 红点类型
/// @param num 未读数
- (void)updateWithBusinessType:(GCUnreadBusinessType)businessType
                     badgeType:(GCBadgeType)badgeType
                           num:(NSUInteger)num {
    
    [GCUnreadNode updateWithBusinessType:businessType
                               badgeType:badgeType
                                     num:num
                                rootNode:self.config.rootNode];
}

/// 添加监听
/// @param observer 监听者
/// @param businessType 业务类型
- (void)addNodeObserver:(id<GCUnreadUpdateProtocol>)observer businessType:(GCUnreadBusinessType)businessType {
    GCUnreadNode *node = [self getNodeWithBusinessType:businessType];
    [node addNodeObserver:observer];
}

/// 移除监听
/// @param observer 监听者
/// @param businessType 业务类型
- (void)removeNodeObserver:(id<GCUnreadUpdateProtocol>)observer businessType:(GCUnreadBusinessType)businessType {
    GCUnreadNode *node = [self getNodeWithBusinessType:businessType];
    [node removeNodeObserver:observer];
}

/// 清除所有红点
- (void)cleanAllRedDot {
    [self.config registerNodes];
}

/// 获取业务节点
- (GCUnreadNode *)getNodeWithBusinessType:(GCUnreadBusinessType)businessType {
    return [self.config.rootNode getNodeWithBusinessType:businessType];
}

/// 获取缓存到磁盘中的业务节点
/// @discussion 一般用于初始化后需要获取红点的缓存信息情况，其他情景需要获取业务节点，统一使用 getNodeWithBusinessType:
- (GCUnreadNode *)getCacheNodeWithBusinessType:(GCUnreadBusinessType)businessType {
    NSString *jsonStr = [MWCache.unreadInfos objectForKey:@(businessType)];
    if (jsonStr) {
        GCUnreadNode *node = [GCUnreadNode yy_modelWithJSON:jsonStr];
        return node;
    }
    return nil;
}

/// 加载缓存
- (void)loadCache {
    [MWCache.unreadInfos enumerateKeysAndObjectsUsingBlock:^(NSNumber*  _Nonnull key, NSString*  _Nonnull obj, BOOL * _Nonnull stop) {
        NSData *jsonData = [obj dataUsingEncoding:NSUTF8StringEncoding];
        NSError *err;
        NSDictionary *content = [NSJSONSerialization JSONObjectWithData:jsonData
                                                            options:NSJSONReadingMutableContainers
                                                              error:&err];
        if(err) {
            return;
        }
        GCBadgeType type = ((NSNumber *)[content objectForKey:@"type"]).unsignedIntegerValue;
        NSNumber *num = [content objectForKey:@"num"];
        [self updateWithBusinessType:key.unsignedIntegerValue badgeType:type num:num.unsignedIntegerValue];
    }];
}

/// 获取业务数据
- (void)getBusinessRedPointData {
    [self loadCache];
    // 获取 我的 浏览过我的 未读数
    [GCMineModuleService getMineTabPoint];
    // 获取动态红点
    [GCMomentModuleService getMomentRedDotInfo];
    // 获取消息未读数
    [GCBadgeService updateBadgeFromLocal];
}

@end
