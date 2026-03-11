//
//  GCMemberListViewController.h
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//
//  成员列表 控制器

#import "GCBaseTableViewController.h"


typedef NS_ENUM(NSUInteger, GCMemberListViewType) {
    GCMemberListViewType_Normal,///<
    GCMemberListViewType_Transfer,///< 群主转让
    GCMemberListViewType_AT,///< 群聊 @
};

@interface QX9_GCMemberListViewController_MY7 : GCBaseTableViewController
//群id
@property (nonatomic, assign) int64_t familyId;

///视图类型
@property (nonatomic, assign) GCMemberListViewType viewType;

///是否为选择模式
@property (nonatomic, assign) BOOL isSelectMode;
///选择回调
@property (nonatomic, copy) void(^selectMemberHandler)(id model);

@end


