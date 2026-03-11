//
//  MWAlerter+IM.h
//  AFBrowser
//
//  Created by pst on 2022/3/27.
//

#import <MWAlerter/MWAlerter.h>
#import <GCPublic/GCUserDetailModel.h>

@class GCFamilyJoinRedPackAlertViewModel;
NS_ASSUME_NONNULL_BEGIN

@interface MWAlerter (IM)
/// 守护弹窗
/// @param chatUser 和登录用户聊天的用户信息
/// @param guardianModel 守护天使信息
/// @param conditionModel 成为守护天使的条件(当前登录用户不是守护者需传)
/// @param bunttonAction 按钮事件回调

+ (instancetype)alertIMGuardWithChatUser:(GCUserModel *)chatUser guardianModel:(GCGuardianModel *)guardianModel conditionModel:(GCGuardianBecomeConditionModel *)conditionModel bunttonAction:(void(^)(NSInteger index))bunttonAction;


/// 甜蜜热聊 - 能量记录弹窗
+ (instancetype)alertIMEnergyRecordView;

/// 甜蜜热聊 - 规则弹窗
/// @param imageUrl 规则长图地址
+ (instancetype)alertIMEnergyRegularViewWithImageUrl:(NSString *)imageUrl;

/// 加入家族红包弹窗
+ (instancetype)alertFamilyJoinRedPackViewWithViewModel:(GCFamilyJoinRedPackAlertViewModel *)viewModel;

@end

NS_ASSUME_NONNULL_END
