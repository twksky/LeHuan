//
//  GCAudioRoomListViewController.h
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/12.
//
//  语聊房列表控制器

#import "GCBaseTableViewController.h"

@interface QX9_GCAudioRoomListViewController_MY7 : GCBaseTableViewController

/* 家族id */
@property(nonatomic,assign)int64_t familyId;

// 创建房间
@property (nonatomic, copy) void(^createRoomActionHandler)(void);

// 进入房间
@property (nonatomic, copy) void(^enterRoomActionHandler)(int64_t roomId);
@end



