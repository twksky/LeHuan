//
//  GCMineHeaderView.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/14.
//
// 个人中心 头部view

#import <UIKit/UIKit.h>
#import <GCPublic/GCUserModel.h>
#import "QX9_GCMyPageModel_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>
#import "QX9_GCSignInTaskListModel_MY7.h"
@class GCBannerListModel;

NS_ASSUME_NONNULL_BEGIN
// 我的 头部点击响应的时间类型
typedef enum : NSUInteger {
    GCMineHeaderTypeUserInfo, //用户信息
    GCMineHeaderTypeFriend, //好友
    GCMineHeaderTypeFollow, //关注
    GCMineHeaderTypeFans, //粉丝
    
    GCMineHeaderTypeProtect, //守护
    GCMineHeaderTypeFamily, //家族
    GCMineHeaderTypeIncome,  //收益
    GCMineHeaderTypeRecharge, //充值
    GCMineHeaderTypeNoble, //贵族
    GCMineHeaderTypeShare, //分享
    
    GCMineHeaderTypeEdit, //编辑
    GCMineHeaderTypeOpenNoble, //开通贵族
    GCMineHeaderTypeSignIn, //签到
    GCMineHeaderTypeVisitMe, //谁看过我
    GCMineHeaderTypeKnapsack //背包
} GCMineHeaderType;

@interface QX9_GCMineHeaderView_MY7 : UIView

@property (nonatomic, copy) void(^itemModuleClickBlk)(GCMineHeaderType type);
/// 数据初始化
/// @param userInfo 用户信息
- (void)setUserInfo:(GCUserModel *)userInfo;

/// 其他数据
/// @param myPage 我的
- (void)setOtherInfo:(QX9_GCMyPageModel_MY7 *)myPage;

/// 签到数据
/// @param signModel 签到信息模型
- (void)setSignInfo:(QX9_GCSignInTaskListModel_MY7 * _Nullable)signModel;
/// 设置banner数据
//- (void)setBannerInfo:(GCBannerListModel *_Nullable)bannerInfo;

@end

NS_ASSUME_NONNULL_END
