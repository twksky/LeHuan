//
//  GCSocketClientDelegate.h
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"

@class GCMessage;

@protocol GCSocketClientDelegate <NSObject>

/*!
 * @brief Socket连接服务器的状态变化时，会收到该回调
 *
 * @param state 连接状态，参考<GCConnectionState>枚举
 */
- (void)connectionStateDidChange:(GCConnectionState)state;


#pragma mark - 登录相关

/*!
 * @brief 需要重新登录（登录失效）
 */
- (void)didReceivedNeedsLoginResponse;

/*!
 * @brief 需要重新登录（抢登）
 */
- (void)didReceivedOtherLoginResponse:(NSDictionary *)bodyDic;

/*!
 * @brief 退出登录
 */
- (void)logout;


#pragma mark - 消息相关
/// 收到聊天消息
- (BOOL)didReceivedMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到系统通知
- (BOOL)didReceivedSystemMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

///收到群聊 通知
- (BOOL)didReceivedGroupMessage:(GCMessage *)message isOffline:(BOOL)isOffline;


- (void)didReceivedNativePaySuccess:(GCMessage *)message;

#pragma mark - 通话计时时间处理
- (void)didReceivedRtcTimeMessage:(GCMessage *)message;

@end



