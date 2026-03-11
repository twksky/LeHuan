//
//  GCAudioRoomRankListViewController.h
//  GCRoom
//
//  Created by 桓征 on 2022/3/29.
//
//  语音房排行榜控制器

#import "GCBaseViewController.h"
#import "QX9_GCAudioRoomRankDetailViewController_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAudioRoomRankListViewController_MY7 : GCBaseViewController

/** 选中的index */
@property (nonatomic, assign) GCAudioRoomRankType selectedIndex;
//房间模式
@property (nonatomic, assign) GCRoomMode roomMode;

//语音房间id
@property (nonatomic, assign) int64_t roomId;
//选中某个用户
@property (nonatomic, copy) void(^didSelectHandler)(int64_t userId);

@end



