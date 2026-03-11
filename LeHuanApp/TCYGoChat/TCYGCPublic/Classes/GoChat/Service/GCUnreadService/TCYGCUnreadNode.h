//
//  GCUnreadNode.h
//  GCPublic
//
//  Created by HuanZheng on 2022/3/2.
//
// 红点节点模型

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"
#import "GCUnreadUpdateProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCUnreadNode : NSObject
//业务类型
@property (nonatomic, assign) GCUnreadBusinessType businessType;
//红点类型
@property (nonatomic, assign) GCBadgeType type;
//未读数（GCBadgeTypeNumber 类型）
@property (nonatomic, assign) NSUInteger num;
//子红点节点
@property (nonatomic, strong) NSMutableArray<GCUnreadNode *> *childNodes;
//父红点节点
@property (nonatomic, weak) GCUnreadNode *superNode;
//离线后是否需要缓存到磁盘
@property (nonatomic, assign) BOOL needCache;

/// 初始化
- (instancetype)initWithBusinessType:(GCUnreadBusinessType)businessType;

/// 从某个节点开始获取对应业务类型的子节点
- (GCUnreadNode *)getNodeWithBusinessType:(GCUnreadBusinessType)businessType;

/// 刷新节点
/// @param businessType 业务类型
/// @param badgeType 红点类型
/// @param num 未读数
/// @param rootNode root节点
+ (void)updateWithBusinessType:(GCUnreadBusinessType)businessType
                     badgeType:(GCBadgeType)badgeType
                           num:(NSUInteger)num
                      rootNode:(GCUnreadNode *)rootNode;

/// 添加监听者
- (void)addNodeObserver:(id<GCUnreadUpdateProtocol>)observer;

/// 移除监听者
- (void)removeNodeObserver:(id)observer;

@end

NS_ASSUME_NONNULL_END
