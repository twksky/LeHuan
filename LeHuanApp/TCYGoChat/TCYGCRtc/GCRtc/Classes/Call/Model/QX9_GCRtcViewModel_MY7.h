//
//  GCRtcViewModel.h
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//
//  音视频通话 viewModel

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMessage.h>
#import <GCPublic/GCRtcInfo.h>

#import "QX9_GCRtcChannelModel_MY7.h"
#import "QX9_GCRtcMember_MY7.h"
// 通话倒计时
#import "QX9_GCRtcCountDownInfo_MY7.h"
#import "QX9_GCFreeCardModel_MY7.h"


/// 本地渲染视图的状态，默认小屏
typedef NS_ENUM(NSUInteger, GCVideoViewState) {
    GCVideoViewStateSmallScreen, // 小屏  展开（小窗为自己）
    GCVideoViewStateFullScreen,  // 全屏  收起小窗为对方
};

#pragma mark - 会话人的身份
typedef NS_ENUM(NSUInteger, GCCallDirection) {
    GCCallDirectionCaller, // 呼叫方
    GCCallDirectionCallee, // 被呼叫方
};

#pragma mark - 通话结束原因
typedef NS_ENUM(NSUInteger, GCCallEndReason) {
    GCCallEndReasonDeviceCallIncome = 94, // 手机来电
    GCCallEndReasonHasNoNet = 95, // 断网
    GCCallEndReasonCreateRoomFailed = 97, // 创建房间失败
    GCCallEndReasonJoinRoomFailed = 98, // 加入房间失败
    GCCallEndReasonLocalHangup = 99, // 自己挂断
    GCCallEndReasonRemoteHangup = GCRtcEventHangup, // 对方挂断
    GCCallEndReasonFailed = GCRtcEventFailed, // 通话失败，当作连接超时处理
    GCCallEndReasonCancel = GCRtcEventCancel, // 取消邀请
    GCCallEndReasonReject = GCRtcEventReject, // 对方拒接
    GCCallEndReasonBusy   = GCRtcEventBusy, // 对方占线
    GCCallEndReasonNoResponse = GCRtcEventNoResponse, // 对方没有响应
    GCCallEndReasonUnsupported = GCRtcEventUnsupported, // 功能/版本 不支持
    GCCallEndReasonException = GCRtcEventException, // 通话异常

//    GCCallEndReasonNotFriend              = 603, // 不是对方好友
//    GCCallEndReasonAccountCancelled       = 604, // 账号已注销
//    GCCallEndReasonAccountBanned          = 605, // 账号被封禁
//    GCCallEndReasonBlacklisted            = 606, // 对方把您加入黑名单
//    /// 退出登录
//    GCCallEndReasonLogOut,
//    /// 欠费
//    GCCallEndReasonServiceArrearages,
//    /// 意外中断
//    GCCallEndReasonError,
    /// 对方不在线
//    GCCallEndReasonRemoteOffline,
//    GCCallEndReasonDestroy,
};


@interface QX9_GCRtcViewModel_MY7 : NSObject

/** 房间信息 */
@property (nonatomic, strong) QX9_GCRtcChannelModel_MY7 *channel;

/** 通话信息 */
@property (nonatomic, strong) GCRtcInfo    *rtcInfo;

/** 通话倒计时心心念*/
@property (nonatomic, strong) QX9_GCRtcCountDownInfo_MY7 *countdownInfo;

// 语音卡、视频卡、聊天卡信息
@property (nonatomic, strong) QX9_GCFreeCardModel_MY7 *freeCardInfo;

/** 音视频房间成员：自己 */
@property (nonatomic, strong) QX9_GCRtcMember_MY7  *local;

/** 单聊音视频房间成员：对方 */
@property (nonatomic, strong) QX9_GCRtcMember_MY7  *remote;

/** 通话类型 */
@property (nonatomic, assign) GCCallType     callType;

/** 入口 */
@property (nonatomic, assign) GCRtcEntrance  entrance;

/**本地自定义入口**/
@property (nonatomic, assign) GCAppNativeRtcEntrance  nativeEntrance;

/** 当前展示的LocalView的状态，不一定是正确的状态，例如：当fullScreenView为remoteView时，再缩放通话窗口，此时应切换 到floatView展示remoteView，当重新放大时，需要取之前记录的lastLocalViewState来恢复fullScreenView的View */
@property (nonatomic, assign) GCVideoViewState   localViewState;
 
/** 记录在缩小前的localView的状态 */
@property (nonatomic, assign) GCVideoViewState   lastLocalViewState;

/** 匹配状态 */
@property (nonatomic, assign) GCRtcMatchStatus   matchStatus;

/** 通话状态 */
@property (nonatomic, assign) GCCallStatus       status;

@property (nonatomic, assign) GCResponseCode endCode;

//免费金币限制, 如果免费金币用完挂断电话 kind = 1
@property (nonatomic ,assign) GCRtcEventKind endKind;

/** 从定时器开启就记录的时间 */
@property (nonatomic ,assign)int64_t     totalTime;

/** 记录连接中的等待时间 */
@property (nonatomic, assign) int64_t   connectTime;

/** 记录心跳时间 */
@property (nonatomic, assign) int64_t   heartBeatTime;

/** 记录等待对方应答的时间 */
@property (nonatomic, assign) int64_t   replyTime;

/** 通话开始的时间，毫秒 */
@property (nonatomic, assign) int64_t   startTime;

/** 通话结束的时间，毫秒 */
@property (nonatomic, assign) int64_t   endTime;

/** 通话时长，毫秒 */
@property (nonatomic, assign) int64_t   callTime;

//闪烁时间 15s
@property (nonatomic, assign) int64_t   flickerTime;

/** 剩余可拨打时间，毫秒 */
@property (nonatomic, assign) int64_t leftTime;

// 广告时间间隔10s切换一次
@property (nonatomic ,assign) NSUInteger tipSpaceInterval;

/** 是否连接成功 */
@property (nonatomic, assign) BOOL    connectSuccess;

/** 记录手机是否静音 */
@property (nonatomic, assign) BOOL    isMute;

/** 是否处于浮窗状态 */
@property (nonatomic, assign) BOOL    isFloating;

// 当前广告
@property (nonatomic, assign) NSInteger tipIndex;

// 通话结束后增加亲密度
@property (nonatomic, strong)NSString *intimacy;

// 通话结束女性获得的积分
@property (nonatomic, strong)NSString *point;

// 房间匹配channel
@property (nonatomic ,strong)NSString *matchChannel;

// 记录收到通话违规提示后，持续3面关闭弹框
@property (nonatomic, assign) int32_t rtcIllegallyAlertTime;

// 黑屏时间持续5s
@property (nonatomic ,assign) int32_t rtcIllegallyBlackScrrenTime;

@property (nonatomic, strong) NSString *illegallyTips;

// 用来存储通话违规的内容，如果之前出现过，不再弹框
@property (nonatomic ,strong) NSMutableArray *rtcIllegallyTipsArray;

/// 构造单聊音视频通话方法，发起方
+ (instancetype)callerModelWithCallType:(GCCallType)callType
                           remoteUserId:(int64_t)remoteUserId
                               entrance:(GCRtcEntrance)entrance
                                rtcInfo:(GCRtcInfo *)rtcInfo;

/// 构造单聊音视频通话方法，接收方
+ (instancetype)calleeModelWithReceivedMsg:(GCMessage *)msg;

// 假的拨打页面
+ (instancetype)makeFakeChatVmWithMsg:(GCMessage *)msg;

/// 构造单聊音视频通话方法，速配通话
+ (instancetype)matchModelWithCallType:(GCCallType)callType;

/// 构造单聊音视频通话方法，音视频速配
- (void)matchWithReceivedMsg:(GCMessage *)msg;

/// 获取结束事件的提示语描述
- (NSString *)displayLocalEndReason;

/// 通话时长展示
- (NSString *)displayCallTime;


// 剩余时间 60s 倒计时
- (NSString *)displayLeftTime;

/// 推荐通话金额展示
- (NSString *)displayRecommendCallPrice;

/// 通话类型描述
- (NSString *)displayCallType;

/// 是否语音类型的通话（语音通话 || 语音能量通话 || 语音速配）
- (BOOL)isAudio;

/// 是否速配类型的通话（语音速配 || 视频速配）
- (BOOL)isMatch;

/// 是否能量拨打类型
- (BOOL)isEnergy;

/// 是否推荐类型
- (BOOL)isRecommend;

/// 获取通话发起方Id
- (int64_t)callerId;

/// 是否语音类型的通话（语音通话 || 语音能量通话 || 语音速配）
+ (BOOL)isAudioCallType:(GCCallType)callType;

/// 是否推荐类型的通话（推荐视频通话）
+ (BOOL)isRecommendCallType:(GCCallType)callType;

/// 是否聊天页面的入口
+ (BOOL)isChatEntrance:(GCRtcEntrance)entrance;


- (NSString *)tipsDescription:(NSInteger)index;



@end


