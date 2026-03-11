//
//  GCFamilyUserInfoPopViewController.h
//  GCIM
//
//  Created by xqh on 2022/5/27.
//

#import "GCBaseViewController.h"
#import <GCPublic/GCUserInfoPopView.h>
#import <GCPublic/GCDefines_Enum.h>


@class QX9_GCFamilyUserInfoPopViewController_MY7,GCUserModel,GCFamilyMemberModel,GCFamilyModel;

@protocol GCFamilyUserInfoPopDelegate <NSObject>

- (void)chatUserInfo:(QX9_GCFamilyUserInfoPopViewController_MY7 *)infoView didClickFamily:(int64_t)familyId;

- (void)chatUserInfo:(QX9_GCFamilyUserInfoPopViewController_MY7 *)infoView didClickGoUserDetail:(int64_t)userId;

- (void)chatUserInfo:(QX9_GCFamilyUserInfoPopViewController_MY7 *)infoView didClickFunctionType:(GCUserInfoFuncType)funcType;


@end


@interface QX9_GCFamilyUserInfoPopViewController_MY7 : GCBaseViewController

/** 代理 */
@property (nonatomic, weak) id <GCFamilyUserInfoPopDelegate>  delegate;

/** 用户Id */
@property (nonatomic, assign,readonly) int64_t  userId;
/** 用户详情 */
@property (nonatomic, strong) GCUserModel *user;

@property (nonatomic, strong) GCFamilyModel *family;
@property (nonatomic, strong) GCFamilyMemberModel *member;

@property (nonatomic, assign) float popViewH;

@end
