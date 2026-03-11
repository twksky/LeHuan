//
//  MWAlerter+Mine.h
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/16.
//
// 我的页面弹窗

#import <MWAlerter/MWAlerter.h>
#import "QX9_GCSignInTaskListModel_MY7.h"
#import <GCPublic/GCUserDetailModel.h>



NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger,GCMineAlertType)
{
    GCMineAlertTypeUpdate, //升级
    GCMineAlertTypeComment, //评论
    GCMineAlertTypeRealAuth, //真人认证
    GCMineAlertTypeForceUpdate, //强制升级
};

@interface MWAlerter (Mine)

/// 签到弹窗
/// @param title 标题
/// @param dataModel 数据源
/// @param signInAction 签到点击结果 回调
/// @param closeAction 关闭
+ (instancetype)alertSignInWithTitle:(NSString *)title dataModel:(QX9_GCSignInTaskListModel_MY7 *)dataModel signInAction:(void(^)(GCSignInTaskItem * item, UIButton * signInBtn, void(^signInResultBlk)(BOOL isSuccess, GCSignInTaskItem * item)))signInAction closeAction:(void(^)(NSInteger index))closeAction;

/// 签到后的分享弹窗
/// @param rewardStr 奖励内容
/// @param shareAction 分享点击
+ (instancetype)alertSignInShareWithRewardStr:(NSString *)rewardStr
                                    rewardPic:(NSString *)rewardPic
                                  rewardTitle:(NSString *)rewardTitle
                                  shareAction:(void(^)(void))shareAction;

/// 守护弹窗（ 守护榜单使用）
/// @param title 标题
/// @param des 副标题
/// @param desColor 副标题颜色
/// @param headerUrl 大头像
/// @param headerSmallUrl 小头像
/// @param itemArr 按钮列表
/// @param isFirstBtnRed 第一个按钮是否为红底
/// @param guardianModel 守护天使信息（小头像为守护天使）
/// @param isRedName 是否需要显示贵族红名 如果title 是昵称的话，外部传参需要判读贵族红名
/// @param isAnonymous 是否匿名守护（匿名守护 && 目标用户不是登录用户 && 守护者也不是登录用户）
+ (instancetype)alertGuardWithTitle:(NSString *)title des:(NSString *)des desColor:(UIColor *)desColor headerUrl:(NSString *)headerUrl headerSmallUrl:(NSString *)headerSmallUrl itemArr:(NSArray <NSString *> *)itemArr closeAction:(void(^)(NSInteger index))closeAction isFirstBtnRed:(BOOL)isFirstBtnRed guardianModel:(GCGuardianModel *)guardianModel isRedName:(BOOL)isRedName isAnonymous:(BOOL)isAnonymous;


/// 守护弹窗（守护列表：我守护的，守护我的 使用；用户详情立即守护使用）
/// @param title 标题
/// @param des 副标题
/// @param desColor 副标题颜色
/// @param headerUrl 大头像
/// @param itemArr 按钮列表
/// @param isFirstBtnRed 第一个按钮是否为红底
/// @param guardianModel 守护天使信息（小头像为守护天使）
/// @param isRedName 是否需要显示贵族红名 如果title 是昵称的话，外部传参需要判读贵族红名
/// @param isShowWing 是否显示守护翅膀
+ (instancetype)alertGuardListWithTitle:(NSString *)title des:(NSString *)des desColor:(UIColor *)desColor headerUrl:(NSString *)headerUrl itemArr:(NSArray <NSString *> *)itemArr closeAction:(void(^)(NSInteger index))closeAction isFirstBtnRed:(BOOL)isFirstBtnRed guardianModel:(GCGuardianModel *)guardianModel isRedName:(BOOL)isRedName isShowWing:(BOOL)isShowWing;

// 我的弹窗 发现版本 app评价 上传真人照片
+ (instancetype)alertMineWithType:(GCMineAlertType)type title:(NSString *)title des:(NSString *)des actionBlk:(void(^)(NSInteger index))actionBlk;

/// 填写邀请码弹窗
/// @param completion 回调
+ (instancetype)alertFillInInviteCode:(void(^)(BOOL isCancel, NSString *_Nullable inviteCode, dispatch_block_t hideHandler))completion;



/// 编辑微信
+ (instancetype)alertEditWeChatView;


// 复制微信
+ (instancetype)alertCopyWeChat;

@end

NS_ASSUME_NONNULL_END
