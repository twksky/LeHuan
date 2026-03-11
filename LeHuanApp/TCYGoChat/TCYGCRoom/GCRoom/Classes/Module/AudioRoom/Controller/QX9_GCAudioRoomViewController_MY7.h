//
//  GCAudioRoomViewController.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//  家族语音房间控制器

#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAudioRoomViewController_MY7 : GCBaseViewController

/** 房间Id */
@property (nonatomic, assign) int64_t            roomId;

/** 房间模式，用于首次进入请求接口，房间模式可能发生变化，这个属性不是实时的，请使用roomModel里的mode */
@property (nonatomic, assign) GCRoomMode         mode;

/*!
 * @brief 加入房间后跳转语聊房
 *
 * @discussion
 * 由于加入房间后会马上收到消息，所以必须先加载页面和Presenter，否则可能会有消息丢失
 */
- (void)pushRoomVcAfterJoinedRoom;

/// 离开房间
- (void)leaveRoom:(GCLeaveRoomOption)option;

@end



