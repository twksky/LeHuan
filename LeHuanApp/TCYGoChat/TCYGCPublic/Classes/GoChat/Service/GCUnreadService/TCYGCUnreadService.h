//
//  GCUnreadService.h
//  Pods
//
//  Created by HuanZheng on 2022/3/2.
//
// 未读红点管理服务

#import <Foundation/Foundation.h>
#import "GCPublic.h"
#import "GCUnreadNode.h"
#import "GCUnreadUpdateProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCUnreadService : NSObject

/// 单例
+ (nonnull GCUnreadService *)shareInstance;

/// 刷新节点
/// @param businessType 业务类型
/// @param badgeType 红点类型
/// @param num 未读数
- (void)updateWithBusinessType:(GCUnreadBusinessType)businessType
                     badgeType:(GCBadgeType)badgeType
                           num:(NSUInteger)num;

/// 添加监听
/// @param observer 监听者
/// @param businessType 业务类型
- (void)addNodeObserver:(id<GCUnreadUpdateProtocol>)observer businessType:(GCUnreadBusinessType)businessType;

/// 移除监听
/// @param observer 监听者
/// @param businessType 业务类型
- (void)removeNodeObserver:(id<GCUnreadUpdateProtocol>)observer businessType:(GCUnreadBusinessType)businessType;

/// 获取业务节点
- (GCUnreadNode *)getNodeWithBusinessType:(GCUnreadBusinessType)businessType;

/// 获取缓存到磁盘中的业务节点
/// @discussion 一般用于初始化后需要获取红点的缓存信息情况，其他情景需要获取业务节点，统一使用 getNodeWithBusinessType:
- (GCUnreadNode *)getCacheNodeWithBusinessType:(GCUnreadBusinessType)businessType;

/// 获取业务数据
- (void)getBusinessRedPointData;
@end

NS_ASSUME_NONNULL_END
