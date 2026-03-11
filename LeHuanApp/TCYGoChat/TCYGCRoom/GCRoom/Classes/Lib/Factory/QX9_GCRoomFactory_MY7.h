//
//  GCRoomFactory.h
//  GCRoom
//
//  Created by alfie on 2022/6/22.
//
//  房间工厂类

#import <Foundation/Foundation.h>
#import "GCAudioRoomMicViewProtocol.h"

@interface QX9_GCRoomFactory_MY7 : NSObject

/// 根据房间模式 构造麦位视图
+ (UIView <GCAudioRoomMicViewProtocol> *)productMicView:(GCAudioRoomViewModel *)roomVm;


@end



