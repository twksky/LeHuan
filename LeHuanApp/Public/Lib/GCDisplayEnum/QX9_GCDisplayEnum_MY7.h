//
//  GCDisplayEnum.h
//  GCPublic
//
//  Created by apple on 2022/1/17.
//
//  枚举描述

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"

@class GCMessage;

@interface QX9_GCDisplayEnum_MY7 : NSObject

/**
 * @brief 返回OP描述
 */
+ (NSString *)displayOption:(GCReqOp)option;

/**
 * @brief 返回消息类型描述
 */
+ (NSString *)displayMsgType:(GCMessageType)msgType;


@end



