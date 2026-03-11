//
//  GCBadgeService.h
//  GCPublic
//
//  Created by alfie on 2022/3/9.
//
//  角标处理服务

#import <Foundation/Foundation.h>
#import "GCApi.h"

@class GCConversation, GCMessage;

@interface TCYGCBadgeService : NSObject

/*!
 * @brief 将一个会话的角标清空
 *
 * @param conversation  要清空的会话
 * @param completion    回调
 */
+ (void)clearBadgeForConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion;

/// 角标增加
+ (void)addBadge:(int64_t)badge;

/// 角标减少
+ (void)minusBadge:(int64_t)badge;

/// 从本地更新角标，启动APP时读取一次
+ (void)updateBadgeFromLocal;

@end



