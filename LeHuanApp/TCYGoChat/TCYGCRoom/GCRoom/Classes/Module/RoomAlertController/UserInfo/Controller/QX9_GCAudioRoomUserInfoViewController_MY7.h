//
//  GCAudioRoomUserInfoViewController.h
//  GCRoom-GCRoom
//
//  Created by 轻风 on 2022/4/12.
//
//  语聊房用户信息控制器

#import "GCBaseTableViewController.h"
#import <GCPublic/GCDefines_Enum.h>


@class QX9_GCAudioRoomUserInfoViewController_MY7,GCAudioRoomViewModel,GCUserModel;

@protocol QX9_GCAudioRoomUserInfoDelegate_MY7 <NSObject>

- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickFamily:(int64_t)familyId;

- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickGoUserDetail:(int64_t)userId;

- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickFunctionType:(GCUserInfoFuncType)funcType;

- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickAuctionHistory:(int64_t)userId;
@end


@interface QX9_GCAudioRoomUserInfoViewController_MY7 : GCBaseViewController

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomUserInfoDelegate_MY7>  delegate;

/** 用户Id */
@property (nonatomic, assign,readonly) int64_t  userId;
/** 用户详情 */
@property (nonatomic, strong) GCUserModel *user;

@property (nonatomic, strong) GCAudioRoomViewModel *roomVm;

@property (nonatomic, assign) float popViewH;

@end



