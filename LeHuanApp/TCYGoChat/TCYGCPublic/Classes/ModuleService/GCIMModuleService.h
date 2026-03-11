//
//  GCIMModuleService.h
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//
//  IM组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>

#if __has_include(<GCPublic/GCDefines_Enum.h>)
#import <GCPublic/GCDefines_Enum.h>
#else
#import "GCDefines_Enum.h"
#endif

@class GCUserModel,GCMessage,GCMessageContent, GCConversation, GCFamilyModel;
@class GCUserRollChatItem;
@interface GCIMModuleService : NSObject <MWAssetsProtocol>

/// 获取IM消息控制器
+ (UIViewController *)getIMViewController;

/// 获取家族控制器
+ (UIViewController *)getFamilyController;

+ (UIViewController *)getGCIMDebugViewController;

///获取聊天会话
+ (UIViewController *)getChatViewControllerWithUser:(GCUserModel *)user;

/// 获取聊天会话控制器
/// @param conversationId conversationId
/// @param type type
+ (UIViewController *)getChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type;


+ (UIViewController *)getChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type rollChat:(GCUserRollChatItem *)rollChat;

// 通过微信设置（亲密度提升进入）
+ (UIViewController *)getChatViewControllerFromWeChatWithConversationId:(int64_t)conversationId;

// 通过爱神守护进
+ (UIViewController *)getChatViewControllerFromGuardAngelWithConversationId:(int64_t)conversationId;

///进入群聊
+ (void)enterFamilyChatWithFamilyId:(int64_t)familyId;

/// 获取聊天会话，且定位到某条消息
/// @param msg 需定位到消息
/// @param conversationId conversationId
/// @param type type
+ (UIViewController *)getChatViewControllerWithIndexMsg:(GCMessage *)msg ConversationId:(int64_t)conversationId type:(GCConversationType)type;


/// 好友seg页面
/// @param index 索引
+ (UIViewController *)getFriendViewControllerInIndex:(NSInteger)index;


/// 获取聊天广场页面
+ (UIViewController *)getChatSquareViewController;

/// 获取聊天室/家族 详情
/// @param roomId 家族id
+ (UIViewController *)getChatRoomDetaillViewControllerWithRoomId:(int64_t)roomId;


/// 推荐家族 弹窗
/// @param noDataBlk 无推荐数据回调
/// @param title 标题
/// @param des 描述
+ (void)alertFamilyRecommendNoDataBlk:(void(^)(void))noDataBlk title:(NSString *)title des:(NSString *)des;


/// 设置 备注名
/// @param user 用户
+ (UIViewController *)getRemarkNameViewControllerWithUser:(GCUserModel *)user;

/// 家族详情
+ (UIViewController *)getFamilyDetailViewControllerWithFamilyId:(int64_t)familyId;

/// 是否处于会话页面
+ (BOOL)isInConversation;

/// 转发消息
/// @param msgContent 消息内容
/// @param fromCtl 上级ctl
+ (void)forwardMsgContent:(GCMessageContent *)msgContent fromCtl:(UIViewController *)fromCtl;

/// 转发消息
+ (void)forwardMessage:(GCMessageContent *)msgContent currentConversation:(GCConversation *)currentConversation;

/// 切换消息我的好友 对应的tab
/// @param index 二级索引
+ (void)selectTabFriendIndex:(NSInteger)index;

/// 获取语聊房转发消息选择对象控制器
/// @param isPlayRoom 是否为娱乐房
/// @param selectUserOrFamilyHandler 回调
+ (UIViewController *)getMessageForwardVCForAudioRoomInvite:(BOOL)isPlayRoom selectUserOrFamilyHandler:(void(^)(GCUserModel *user,GCFamilyModel *family))selectUserOrFamilyHandler;


/// 获取认证页面
/// @param createAuthType 认证类型
+ (UIViewController *)getAuthViewControllerWithCreateAuthType:(GCCreateAuthType)createAuthType;

/// 获取家族管理控制器
/// @param familyId 家族id
+ (UIViewController *)getFamilySettingViewControllerWithFamilyId:(int64_t)familyId;

/// 发送被对方拉黑的tips提示消息
/// blockFromLocal：ture-自己将对方拉黑，false-对方将我拉黑
+ (void)sendBlockTipsMessageToUser:(int64_t)userId blockFromLocal:(BOOL)blockFromLocal;

/// 音视频通话，对方设置免打扰，发送（先送个礼物吧）tips提示消息
+ (void)sendRtcMuteTipsMessageToRemoteUser:(int64_t)remoteUserId;

/// 搭讪
+ (void)likeUser:(int64_t)userId;

+ (void)selectIMHomeVc;
@end


