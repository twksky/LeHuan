//
//  GCCreateChatRoomViewController.h
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//
//  创建聊天室 控制器

#import "GCBaseViewController.h"

@interface QX9_GCCreateChatRoomViewController_MY7 : GCBaseViewController

/// 创建成功
@property (nonatomic, copy) void(^completeBlk)(int64_t familyId);

@end


