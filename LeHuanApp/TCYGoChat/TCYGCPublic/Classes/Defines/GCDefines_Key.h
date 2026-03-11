//
//  GCDefines_Key.h
//  Pods
//
//  Created by alfie on 2022/1/6.
//

#ifndef GCDefines_Key_h
#define GCDefines_Key_h


#pragma mark - 字符串Key定义

/// 网络异常提示语
static NSString * const GCKey_NetWorkUNReachable = @"网络异常，请检查网络";
/// 内部未知错误
static NSString * const GCKey_UnknownError = @"请求超时";
/// 麦克风权限
static NSString * const GCKey_MicPermissionTip = @"您还没有开启麦克风权限，无法录制语音、音频通话以及在语聊房内畅聊";
/// 不支持的消息类型的展示文案
static NSString * const GCKey_UnsupportMsg = @"不支持的消息，请更新最新版本体验新功能哦~";
/// 被封禁提示语
static NSString * const GCKey_BannedTip = @"封禁期间只能提现哦~";
/// 音频通话中的提示
static NSString * const GCKey_AudioCallingTip = @"正在语音通话，请稍后再试";
/// 音频速配匹配中的提示
static NSString * const GCKey_AudioMatchingTip = @"正在语音速配匹配，请稍后再试";
/// 音频速配通话中的提示
static NSString * const GCKey_AudioMatchTip = @"正在语音速配通话，请稍后再试";
/// 视频速配匹配中的提示
static NSString * const GCKey_VideoMatchingTip = @"正在视频速配匹配，请稍后再试";
/// 视频通话中的提示
static NSString * const GCKey_VideoCallingTip = @"正在视频通话，请稍后再试";
/// 视频速配通话中的提示
static NSString * const GCKey_VideoMatchTip = @"正在视频速配通话，请稍后再试";
/// 用户已注销的提示
static NSString * const GCKey_AccountRevokedTip = @"该用户已注销";

#pragma mark - 值定义
/// 家族广场会话id
static int64_t const GCConversationId_FamilySquare = -1;
/// 聊天广场会话id
static int64_t const GCConversationId_ChatSquare = -2;
/// 谁看过我会话id
static int64_t const GCConversationId_Visitor = -100;

/// 主持人麦位Id
static int64_t const GCId_HostMic = -1;

/// 嘉宾位麦位Id
static int64_t const GCId_GuestMic = -2;

/// 撤回消息后可编辑的时间(毫秒)，5分钟
static int64_t const GCKey_RecallEditDuration = 300000;

/// 可撤回消息的时间（毫秒），2分钟
static int64_t const GCKey_RecallEnableDuration = 120000;


#pragma mark - 消息列表
// 小秘书secretary id
static int64_t const GCConversationId_SecretaryId = -1002;

// 活动助手
static int64_t const GCConversationId_HelperId = -1001;

// 未回复消息
static int64_t const GCConversationId_NoReplyMessageId = -1011;

// 女性用户昨日收益用户信息
static int64_t const GCConversationId_YstIncomeId = -1012;


#endif /* GCDefines_Key_h */
