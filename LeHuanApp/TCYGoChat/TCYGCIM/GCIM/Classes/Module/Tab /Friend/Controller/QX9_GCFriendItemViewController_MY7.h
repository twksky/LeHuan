//
//  GCFriendItemViewController.h
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//
//  消息-好友 子控制器（亲密、关注、粉丝）

#import "GCBaseTableViewController.h"
#import "GCFriendDataInteractPotocol.h"

@class QX9_GCFriendModel_MY7;

typedef NS_ENUM(NSInteger, GCFriendItemType) {
    GCFriendItemTypeClose,       //亲密
    GCFriendItemTypeAttention,   //关注
    GCFriendItemTypeFans,        //粉丝
};

@interface QX9_GCFriendItemViewController_MY7 : GCBaseTableViewController<GCFriendDataInteractPotocol>
//类型
@property (nonatomic, assign) GCFriendItemType itemType;
//父controller
@property (nonatomic, weak) UIViewController<GCFriendDataInteractPotocol> *superController;
//是否为选择模式
@property (nonatomic, assign) BOOL isSelectMode;
//选择回调
@property (nonatomic, copy) void(^didSelectedHandler)(QX9_GCFriendModel_MY7 *model);

/// 改变排序方式，只有亲密列表支持
- (void)changeOrderType;

@end


