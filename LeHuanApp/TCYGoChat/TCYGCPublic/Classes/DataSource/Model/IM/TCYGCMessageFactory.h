//
//  GCMessageFactory.h
//  GCPublic
//
//  Created by alfie on 2022/3/23.
//
//  消息工厂类

#import <Foundation/Foundation.h>
#import "GCMessage.h"

@interface TCYGCMessageFactory : NSObject

/*!
 * @brief 构造家族邀请消息
 *
 * @param familyId   家族Id
 * @param avatar     家族头像
 * @param name       家族名称
 * @return 返回 <GCMessageContent> 实例
 */
+ (__kindof GCMessageContent *)familyInviteContentWithId:(int64_t)familyId avatar:(NSString *)avatar name:(NSString *)name;

/*!
 * @brief 构造语聊房邀请消息
 *
 * @param roomId 房间Id
 * @param avatar 房间头像
 * @param name   房间名称
 * @return 返回 <GCMessageContent> 实例
 */
+ (__kindof GCMessageContent *)audioRoomInviteContentWithId:(int64_t)roomId avatar:(NSString *)avatar name:(NSString *)name mode:(GCRoomMode)mode token:(NSString *)token;

/// 发送被对方拉黑的tips提示消息
/// blockFromLocal：ture-自己将对方拉黑，false-对方将我拉黑
+ (void)sendBlockTipsMessageToUser:(int64_t)userId blockFromLocal:(BOOL)blockFromLocal;

/// 音视频通话，对方设置免打扰，发送（先送个礼物吧）tips提示消息
+ (void)sendRtcMuteTipsMessageToRemoteUser:(int64_t)remoteUserId;

@end



