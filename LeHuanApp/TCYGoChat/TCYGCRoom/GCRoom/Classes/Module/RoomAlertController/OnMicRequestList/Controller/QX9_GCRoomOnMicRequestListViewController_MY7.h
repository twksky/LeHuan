//
//  GCRoomOnMicRequestListViewController.h
//  GCRoom
//
//  Created by 桓征 on 2022/6/21.
//
//  语聊房-申请上麦列表控制器

#import "GCBaseTableViewController.h"

@class GCUserModel;

@interface QX9_GCRoomOnMicRequestListViewController_MY7 : GCBaseTableViewController

/// 房间id
@property (nonatomic, assign) int64_t roomId;

/// 是否处于管理员模式
@property (nonatomic, assign) BOOL isAdminMode;

/// 跳转到用户详情
@property (nonatomic, copy) void(^jump2UserDetailHandler)(int64_t userId);

/// 请求上麦申请数据成功回调
@property (nonatomic, copy) void(^getRefreshDataSuccessHandler)(NSArray<GCUserModel *> *userList);

/// 处理完单条申请数据回调
@property (nonatomic, copy) void(^processApplyCompleteHandler)(int64_t userId);

@end



