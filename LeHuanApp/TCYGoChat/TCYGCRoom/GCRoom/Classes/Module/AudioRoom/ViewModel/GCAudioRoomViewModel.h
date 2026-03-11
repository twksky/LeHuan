//
//  GCAudioRoomViewModel.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//  语音房VM

#import <Foundation/Foundation.h>
#import "QX9_GCRoomSettingItemModel_MY7.h"
#import "QX9_GCAudioRoomChatBarViewModel_MY7.h"
#import <GCPublic/GCConversation.h>
#import "QX9_GCRoomModel_MY7.h"
#import "GCRoomMicModel.h"
#import "QX9_GCAuctionModel_MY7.h"
#import "QX9_GCMatchMakingModel_MY7.h"
#import "QX9_GCMatchMakingMicModel_MY7.h"

/// 语聊房定时器事件源
typedef NS_OPTIONS(NSUInteger, GCAudioRoomTimerActions) {
    GCAudioRoomTimerActionOffline = 1 << 0, ///< 用户掉线倒计时事件
    GCAudioRoomTimerActionOnMicInvitation = 1 << 1, ///< 收到上麦邀请的倒计时事件
};

/// 语聊房弹窗优先级
typedef NS_ENUM(NSUInteger, GCRoomViewLevel) {
    GCRoomViewLevel_Default, ///< 默认优先级，0
    GCRoomViewLevel_GiftAnimation    = 3000, ///< 礼物动效
    GCRoomViewLevel_StatusAnimation  = 3001, ///< 流程动效（配对成功、配对失败）
    GCRoomViewLevel_Banned           = 9999, ///< 房间被封禁页面，优先级最高！
};


@interface GCAudioRoomViewModel : NSObject

/** 房间Id */
@property (nonatomic, assign) int64_t      roomId;

/** 房间模式 */
@property (nonatomic, assign) GCRoomMode   mode;

/** 房间信息模型 */
@property (nonatomic, strong) QX9_GCRoomModel_MY7  *room;

/** 声网房间信息 */
@property (nonatomic, strong) GCRoomChannelModel   *channel;

/** 拍拍数据 */
@property (nonatomic, strong) QX9_GCAuctionModel_MY7       *auction;

/** 公屏消息数据 */
@property (nonatomic, strong) NSMutableArray <GCMessage *> *msgs;

/** 房间所有麦位数据 */
@property (nonatomic, strong) NSMutableArray <GCRoomMicModel *> *mics;

/** 房间所有普通麦位数据（非主持人和嘉宾） */
@property (nonatomic, strong) NSMutableArray <GCRoomMicModel *> *memberMics;

/** 相亲房心动约会环节 - 配对成功麦位数据 */
@property (nonatomic, strong) NSMutableArray <QX9_GCMatchMakingMicModel_MY7 *> *matchMakingMics;

/** 相亲房心动约会环节 - 未配对麦位数据 */
@property (nonatomic, strong) NSMutableArray <GCRoomMicModel *> *unmatchedMics;

/** 房间成员数组 */
@property (nonatomic, strong) NSMutableArray <QX9_GCRoomMember_MY7 *>   *members;

/** 记录说话中的成员 */
@property (nonatomic, strong) NSMutableDictionary  *speakingMembers;

/** 自己对应的房间成员信息 */
@property (nonatomic, strong) QX9_GCRoomMember_MY7    *localMember;

/** 房主对应的成员信息 */
@property (nonatomic, strong) QX9_GCRoomMember_MY7    *owner;

/** 主持人对应的成员信息 */
@property (nonatomic, strong) QX9_GCRoomMember_MY7    *host;

/** 嘉宾对应的成员信息 */
@property (nonatomic, strong) QX9_GCRoomMember_MY7    *guest;

/** 主持人对应的麦位信息 */
@property (nonatomic, strong) GCRoomMicModel  *hostMic;

/** 嘉宾对应的麦位信息 */
@property (nonatomic, strong) GCRoomMicModel  *guestMic;

/** ChatBarVM */
@property (nonatomic, strong) QX9_GCAudioRoomChatBarViewModel_MY7  *chatBarVm;

/** 定时器事件源，所有事件共用一个定时器，当所有事件都结束时，则停止定时器 */
@property (nonatomic, assign) GCAudioRoomTimerActions      timerActions;

/** 记录房间上麦申请的未处理数量 */
@property (nonatomic, assign) int64_t         onMicRequestsNum;

/** 记录相亲房-心动公布动画的过期时间 */
@property (nonatomic, assign) int64_t         matchedAnimationExpireTime;

/** 邀请上麦的倒计时剩余时间 */
@property (nonatomic, assign) int      onMicInvitationRemainingTime;

/** 相亲房心动约会环节中，心动值排名发生变化，用于KVO刷新 */
@property (nonatomic, assign) BOOL     updateMatchMakingDatingMic;

/** 相亲房心动约会环节中，未配对麦位列表变化，用于KVO刷新 */
@property (nonatomic, assign) BOOL     updateUnmatchedMic;

/** 记录是否播放过相亲房心动公布动画 */
@property (nonatomic, assign) BOOL     didPlayMatchedAnimation;

/** 记录是否正在播放相亲房配对失败动画 */
@property (nonatomic, assign) BOOL     isPlayingUnmatchedAnimation;

/** 记录房间被封禁原因，可用来判断是否被封禁 */
@property (nonatomic, copy) NSString   *bannedReason;

/** 房间页面布局的高度 */
@property (nonatomic, assign) CGFloat room_H;

/** 房间页面布局的导航高度 */
@property (nonatomic, assign) CGFloat room_navi_H;

/// 获取当前语聊房会话类型
- (GCConversationType)conversationType;

/// 获取房间封面
- (NSString *)coverUrl;

/// 获取房间背景图
- (UIImage *)backgroundImage;

/// 获取房间设置Item数据源
- (NSArray <QX9_GCRoomSettingItemModel_MY7 *> *)settingItems;

/// 获取所有已上麦的成员麦位
- (NSMutableArray <GCRoomMicModel *> *)onMemberMics;

/// 获取所有家族成员上麦的麦位，包含自己
- (NSMutableArray <GCRoomMicModel *> *)onFamilyMics;

/// 获取所有在麦上的家族成员，不包含自己
- (NSMutableArray <QX9_GCRoomMember_MY7 *> *)onMicFamilyMembersExclusiveMe;

/// 根据用户Id获取对应麦位，如果不存在，返回nil
- (GCRoomMicModel *)getMicWithUserId:(int64_t)userId;

/// 根据micId获取对应麦位，如果不存在，返回nil
- (GCRoomMicModel *)getMicWithMicId:(int64_t)micId;

/// 返回自己是否为暂离的已配对嘉宾
- (BOOL)isOfflineMatchedMember;

#pragma mark - 更新
/// 更新房间模式
- (void)updateRoomMode:(GCRoomMode)mode;

/// 获取到最新的房间数据，更新VM内部数据
- (void)updateFromRoomData:(NSDictionary *)data;

/// 更新ChatBar的按钮Item
- (void)updateChatBarItems;

/// 用户离开房间（主动离开、掉线离开、被踢出），更新数据
- (void)updateLeaveRoomMember:(int64_t)memberId;

/// 麦位热度更新后，重新统计心动值排名
- (void)updateMicHeartRank:(GCRoomMicModel *)mic;

/// 更新心动约会环节的配对模型
- (void)updateMatchMakingDatingMics;


#pragma mark - 重置
/// 重置房主的成员（房主变化或掉线重连时调用）
- (void)resetOwner;

/// 重置主持人的成员（主持人变化或掉线重连时调用）
- (void)resetHost;

/// 重置嘉宾的成员（嘉宾变化或掉线重连时调用）
- (void)resetGuest;

/// 重置自己的成员（掉线重连调用）
- (void)resetLocalMember;

/// 游戏结束，重置拍拍房数据
- (void)resetAuction;

/// 游戏结束，重置相亲房数据
- (void)resetMatchMaking;


#pragma mark - 富文本
/// 麦上-热度icon富文本-红色
+ (NSAttributedString *)hotAttribute;

/// 麦上-无热度icon富文本-灰色
+ (NSAttributedString *)noHotAttribute;

#pragma mark - 流程名

- (NSString *)auctionStatusName;

- (NSString *)matchMarkingStatusName;

@end



