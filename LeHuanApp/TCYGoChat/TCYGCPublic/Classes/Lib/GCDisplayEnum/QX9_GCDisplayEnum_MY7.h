//
//  GCDisplayEnum.h
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//
//  枚举描述

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"

@class GCMessage;

@interface QX9_GCDisplayEnum_MY7 : NSObject

/**
 * @brief 返回房间消息描述
 */
+ (NSString *)displayRoomMsg:(GCMessage *)msg;

/**
 * @brief 返回OP描述
 */
+ (NSString *)displayOption:(GCReqOp)option;

/**
 * @brief 返回消息类型描述
 */
+ (NSString *)displayMsgType:(GCMessageType)msgType;

/**
 * @brief 返回Code描述
 */
+ (NSString *)displayCode:(GCResponseCode)code;

@end



