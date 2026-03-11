//
//  GCUserInfoPopViewModel.h
//  GCRoom
//
//  Created by xqh on 2022/4/13.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

/// 显示设置管理员按钮风格
typedef NS_ENUM(NSUInteger, GCRoomUserInfoAdminBtnStyle) {
    GCRoomUserInfoAdminBtnStyleNone,   //不显示
    GCRoomUserInfoAdminBtnStyleAdd,    //添加管理员
    GCRoomUserInfoAdminBtnStyleCancel, //取消管理员
};


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoPopViewModel_MY7 : NSObject

/// 房间类型
@property (nonatomic, assign) GCRoomMode roomMode;

/// 所在房间id
@property (nonatomic, assign) int64_t roomId;

///用户
@property (nonatomic, strong) GCUserModel *user;

/// 关注个数
@property (nonatomic, assign) int64_t follow;

/// 粉丝数
@property (nonatomic, assign) int64_t fans;

///是否已经搭讪
@property (nonatomic, assign) BOOL liked;

///禁言状态
@property (nonatomic, assign) GCFamilyMemberMuteType muteStatus;

/// 设置管理员按钮显示风格
@property (nonatomic, assign) GCRoomUserInfoAdminBtnStyle adminBtnStyle;

/// 是否显示拍拍成绩入口
@property (nonatomic, assign) BOOL showAuctionHistoryBtn;

/// 是否具备设置管理员权限
@property (nonatomic, assign) BOOL hasAdminAuth;

/// 组装基础资料展示数据
/// @param userInfo 用户信息
+ (NSMutableArray *)getBaseInfoArrWithUserInfo:(GCUserModel *)userInfo;

/// 初始化
- (instancetype)initWithRoomMode:(GCRoomMode)roomMode roomId:(int64_t)roomId;

/// 设置管理员角色
/// @param isRevoke 是否为取消管理员
- (void)changeAdminRole:(BOOL)isRevoke;

@end

NS_ASSUME_NONNULL_END
