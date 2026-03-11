//
//  GCUnreadConfig.h
//  GCPublic
//
//  Created by HuanZheng on 2022/3/2.
//
// 未读数红点配置类

#import <Foundation/Foundation.h>

@class GCUnreadNode;

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCUnreadConfig : NSObject
//根节点
@property (nonatomic, strong) GCUnreadNode *rootNode;

/// 注册节点
- (void)registerNodes;
@end

NS_ASSUME_NONNULL_END
