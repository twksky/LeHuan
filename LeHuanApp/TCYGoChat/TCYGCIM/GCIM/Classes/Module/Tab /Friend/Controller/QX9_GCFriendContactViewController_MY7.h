//
//  GCFriendContactViewController.h
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//
//  消息-好友-好友（联系人） 控制器

#import "GCBaseTableViewController.h"
#import "GCFriendDataInteractPotocol.h"

@class QX9_GCFriendModel_MY7;

@interface QX9_GCFriendContactViewController_MY7 : GCBaseTableViewController<GCFriendDataInteractPotocol>
//父controller
@property (nonatomic, weak) UIViewController<GCFriendDataInteractPotocol> *superController;
//是否为选择模式
@property (nonatomic, assign) BOOL isSelectMode;
//是否过滤官方账号
@property (nonatomic, assign) BOOL filterOfficialFriend;
//选择回调
@property (nonatomic, copy) void(^didSelectedHandler)(QX9_GCFriendModel_MY7 *model);

@end


