//
//  GCDefines_Notification.h
//  Pods
//
//  Created by apple on 2022/1/6.
//
//  全局通知名称定义文件

//#pragma mark - 通用

/// 网络状态变化

/// Socket连接状态变化

/// Socket连接成功

/// Socket登录认证成功，区别于业务登录成功
static NSString * const GCNotification_SocketLoggedIn = @"GCNotification_SocketLoggedIn";

/// 收到需要重新登录通知
static NSString * const GCNotification_NeedsLogin = @"GCNotification_NeedsLogin";

/// 业务登录成功通知
static NSString * const GCNotification_Login = @"GCNotification_Login";

/// 即将退出登录通知
static NSString * const GCNotification_WillLogout = @"GCNotification_WillLogout";

/// 业务退出登录通知
static NSString * const GCNotification_Logout = @"GCNotification_Logout";

/// 收到账号被封禁通知
static NSString * const GCNotification_AccountBanned = @"GCNotification_AccountBanned";

/// 点击切换tabbar的通知，非重复点击
static NSString * const GCNotification_SelectedTabBarItem = @"GCNotification_SelectedTabBarItem";

/// 重复点击tabbar的通知
static NSString * const GCNotification_ReselectedTabBarItem = @"GCNotification_ReselectedTabBarItem";

/// 拉黑用户成功通知
static NSString * const GCNotification_UserBlockSuccess = @"GCNotification_UserBlockSuccess";

#pragma mark - 聊天消息相关通知
/// 完成拉取离线会话列表
static NSString * const GCNotification_FinishedFetchOfflineConversations = @"GCNotification_FinishedFetchOfflineConversations";

/// 完成拉取某个会话的离线消息
static NSString * const GCNotification_FinishedFetchOfflineConversationMsgs = @"GCNotification_FinishedFetchOfflineConversationMsgs";

/// 完成拉取所有离线消息
static NSString * const GCNotification_FinishedFetchOfflineMsgs = @"GCNotification_FinishedFetchOfflineMsgs";

/// 会话最新一条消息变化的通知，用于更新会话
static NSString * const GCNotification_ConversationLatestMsgDidChange = @"GCNotification_ConversationLatestMsgDidChange";


static NSString * const GCNotification_ConversationisTopDidChange = @"GCNotification_ConversationisTopDidChange";

/// 新增会话的通知，用于更新会话
static NSString * const GCNotification_DidReceivedNewConversation = @"GCNotification_DidReceivedNewConversation";

/// 会话删除的通知，用于更新会话列表
static NSString * const GCNotification_DidReceivedDeleteConversation = @"GCNotification_DidReceivedDeleteConversation";

/// 收到在线聊天消息的通知（单聊、群聊） 以及 本地插入消息（非聊天页面发送）
static NSString * const GCNotification_DidReceivedChatMessage = @"GCNotification_DidReceivedChatMessage";

/// 收到撤回消息的通知
static NSString * const GCNotification_DidReceivedRecallMessage = @"GCNotification_DidReceivedRecallMessage";

/// 收到已读消息的通知
static NSString * const GCNotification_DidReceivedReadMessage = @"GCNotification_DidReceivedReadMessage";

/// Content变化通知，用于通知Msg做更新
static NSString * const GCNotification_MessageContentDidChange = @"GCNotification_MessageContentDidChange";

/// 收到某条消息变化通知
static NSString * const GCNotification_DidReceivedMessageChange = @"GCNotification_DidReceivedMessageChange";

/// 更新金币消息过期状态通知
static NSString * const GCNotification_NeedsUpdatePointExpiredStatus = @"GCNotification_NeedsUpdatePointExpiredStatus";

/// 删除所有会话
static NSString * const GCNotification_DeleteAllConversation = @"GCNotification_DeleteAllConversation";

/// 删除所有未读消息
static NSString * const GCNotification_DeleteAllConversationBadge = @"GCNotification_DeleteAllConversationBadge";

/// 删除会话所有消息
static NSString * const GCNotification_DeleteAllConversationMessage = @"GCNotification_DeleteAllConversationMessage";


/// 关注/取关 成功
static NSString * const GCNotification_DidPayOrCancelAttentionFamily = @"GCNotification_DidPayOrCancelAttentionFamily";


static NSString * const GCNotification_DidPayOrCancelAttention = @"GCNotification_DidPayOrCancelAttention";

//static NSString * const GCNotification_CommonExpressionDidChange = @"GCNotification_CommonExpressionDidChange";

/// 刷新未回复消息界面
static NSString * const GCNotification_RefreshNoRresponsePageList = @"GCNotification_RefreshNoRresponsePageList";

#pragma mark - 系统消息相关通知
/// 收到飘屏消息的通知
static NSString * const GCNotification_DidReceivedGlobalNoticeMsg = @"GCNotification_DidReceivedGlobalNoticeMsg";

/// 收到视频推荐申请通过
static NSString * const GCNotification_DidReceivedVideoRecommendAgreeMsg = @"GCNotification_DidReceivedVideoRecommendAgreeMsg";
#pragma mark - 房

#pragma mark - 音视频相关通知

/// 开始音视频通话
static NSString * const GCNotification_RtcCallStart = @"GCNotification_RtcCallStart";

/// 结束音视频通话
static NSString * const GCNotification_RtcCallEnd = @"GCNotification_RtcCallEnd";

/// 收到音视频异常的通知
static NSString * const GCNotification_DidReceivedRtcException = @"GCNotification_DidReceivedRtcException";

/// 需要更新音视频通话列表的通知
static NSString * const GCNotification_UpdateRtcCallList = @"GCNotification_UpdateRtcCallList";


/// 收到终止匹配的通知
static NSString * const GCNotification_DidReceivedTerminationMatch = @"GCNotification_DidReceivedTerminationMatch";

#pragma mark - 热

#pragma mark - 礼物相关

///礼物发送成功
static NSString * const GCNotification_WillSuccessSendGift = @"GCNotification_WillSuccessSendGift";

static NSString * const GCNotification_StartSendGiftCombo = @"GCNotification_StartSendGiftCombo";

static NSString * const GCNotification_EndSendGiftCombo = @"GCNotification_EndSendGiftCombo";

static NSString * const GCNotification_ReceiveGiftMessageCombo = @"GCNotification_ReceiveGiftMessageCombo";

#pragma mark - 我的模块通知

#pragma mark - 消息tab，选中第一个消息列表tab的通知
static NSString * const GCNotification_SelectMessageTabFirstTab = @"GCNotification_SelectMessageTabFirstTab";

#pragma mark - 数据同步通知

///礼物同步完成通知
static NSString * const GCNotification_SyncGiftConfigEnd = @"GCNotification_SyncGiftConfigEnd";
///礼物同步失败
static NSString * const GCNotification_SyncGiftConfigFail = @"GCNotification_SyncGiftConfigFail";

#pragma mark - 动态模块通知
//动态首页切换到同城tab
static NSString * const GCNotification_MomentJump2TheSameCityList = @"GCNotification_MomentJump2TheSameCityList";
///发送动态成功
static NSString * const GCNotification_SendMomentSuccess = @"GCNotification_SendMomentSuccess";
///收到动态通知
static NSString * const GCNotification_RecieveMomentNotify = @"GCNotification_RecieveMomentNotify";
///发送动态关注新增红点通知
static NSString * const GCNotification_RecieveAttentionMomentNew = @"GCNotification_RecieveAttentionMomentNew";

#pragma mark - 首页模块通知
///获取配置成功，通知首页入口刷新
static NSString * const GCNotification_RecieveGlobalConfigSuccess = @"GCNotification_RecieveGlobalConfigSuccess";

///刷新首页数据
static NSString * const GCNotification_RefreshHomeData = @"GCNotification_RefreshHomeData";

#pragma mark - 离线在线，状态通知

// 点击了一键搭讪
static NSString * const GCNotification_HasFreeChatSuccess = @"GCNotification_HasFreeChatSuccess";

// 访问了visit me ，发送通知
static NSString * const GCNotification_RequestVisitMeSuccess = @"GCNotification_RequestVisitMeSuccess";

#pragma mark - 动态页面

// 动态列表搭讪成功
static NSString * const GCNotification_MomentListAccostSuccess = @"GCNotification_MomentListAccostSuccess";

// 聊天页面弹窗送礼弹框
static NSString * const GCNotification_ShowChatViewGiftView = @"GCNotification_ShowChatViewGiftView";
