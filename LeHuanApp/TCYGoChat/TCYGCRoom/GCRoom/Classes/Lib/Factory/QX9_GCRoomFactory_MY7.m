//
//  GCRoomFactory.m
//  GCRoom
//
//  Created by alfie on 2022/6/22.
//

#import "QX9_GCRoomFactory_MY7.h"
#import "QX9_GCAudioRoomMicView_MY7.h"
#import "QX9_GCRoomMatchMakingMicView_MY7.h"
#import "QX9_GCAudioRoomPaipaiView_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCRoomFactory_MY7

/// 根据房间模式 构造麦位视图
+ (UIView <GCAudioRoomMicViewProtocol> *)productMicView:(GCAudioRoomViewModel *)roomVm {
    switch (roomVm.mode) {
            // 拍拍房
        case GCRoomModeAuction: {
            QX9_GCAudioRoomPaipaiView_MY7 *micView = [[QX9_GCAudioRoomPaipaiView_MY7 alloc] initWithFrame:(CGRectMake(0, roomVm.room_navi_H + 8, Screen_W, GCScaleFloat(275+56)))];
            return micView;
        }
            break;
            
            // 相亲房
        case GCRoomModeMatchMaking: {
            QX9_GCRoomMatchMakingMicView_MY7 *micView = [[QX9_GCRoomMatchMakingMicView_MY7 alloc] initWithFrame:(CGRectMake(0, roomVm.room_navi_H + 8, Screen_W, 275))];
            return micView;
        }
            break;
            
            // 家族语聊房
        default: {
            QX9_GCAudioRoomMicView_MY7 *micView = [[QX9_GCAudioRoomMicView_MY7 alloc] initWithFrame:(CGRectMake(0, roomVm.room_navi_H + 56, Screen_W, 220))];
            return micView;
        }
            break;
    }
}



@end
