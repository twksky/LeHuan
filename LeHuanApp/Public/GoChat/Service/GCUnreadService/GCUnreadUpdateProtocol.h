//
//  GCUnreadUpdateProtocol.h
//  GCPublic
//
//  Created by HuanZheng on 2022/3/2.
//
// 红点更新协议

#import <Foundation/Foundation.h>

@class GCUnreadNode;

@protocol GCUnreadUpdateProtocol <NSObject>
//红点节点发生改变
- (void)unreadNodeUpdate:(GCUnreadNode *)node;

@end

