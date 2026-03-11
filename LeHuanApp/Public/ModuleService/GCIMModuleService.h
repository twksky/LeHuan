//
//  GCIMModuleService.h
//  AFBrowser
//
//  Created by apple on 2022/1/6.
//
//  IM组件服务

#import <Foundation/Foundation.h>
#import <MWAssets/MWAssets.h>
#import "GCDefines_Enum.h"

@class TAUserModel,GCMessage,GCMessageContent, GCConversation;
@class GCUserRollChatItem;
@interface GCIMModuleService : NSObject <MWAssetsProtocol>

/// 获取IM消息控制器
+ (UIViewController *)getIMViewController;

///获取聊天会话
+ (UIViewController *)getChatViewControllerWithUser:(TAUserModel *)user;

/// 获取聊天会话控制器
/// @param conversationId conversationId
/// @param type type
+ (UIViewController *)getChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type;


+ (UIViewController *)getChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type rollChat:(GCUserRollChatItem *)rollChat;

/// 获取聊天会话，且定位到某条消息
/// @param msg 需定位到消息
/// @param conversationId conversationId
/// @param type type
+ (UIViewController *)getChatViewControllerWithIndexMsg:(GCMessage *)msg ConversationId:(int64_t)conversationId type:(GCConversationType)type;


/// 好友seg页面
/// @param index 索引
+ (UIViewController *)getFriendViewControllerInIndex:(NSInteger)index;

/// 设置 备注名
/// @param user 用户
+ (UIViewController *)getRemarkNameViewControllerWithUser:(TAUserModel *)user;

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

/// 获取认证页面
/// @param createAuthType 认证类型
//+ (UIViewController *)getAuthViewControllerWithCreateAuthType:(GCCreateAuthType)createAuthType;

/// 发送被对方拉黑的tips提示消息
/// blockFromLocal：ture-自己将对方拉黑，false-对方将我拉黑
+ (void)sendBlockTipsMessageToUser:(int64_t)userId blockFromLocal:(BOOL)blockFromLocal;

/// 音视频通话，对方设置免打扰，发送（先送个礼物吧）tips提示消息
+ (void)sendRtcMuteTipsMessageToRemoteUser:(int64_t)remoteUserId;

/// 搭讪
+ (void)likeUser:(int64_t)userId;

+ (void)selectIMHomeVc;

@end


