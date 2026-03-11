//
//  GCChatViewModel.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//
//  聊天页面的VM

#import <Foundation/Foundation.h>
#import "GCConversation.h"
#import <AFBrowser/AFBrowserViewController.h>
#import "QX9_GCChatBarModel_MY7.h"
#import "QX9_GCChatActivityModel_MY7.h"
#import "GCUserDetailModel.h"

// 自己还是or 其他详情
typedef NS_ENUM(NSUInteger, ChatViewFromType) {
    ChatViewFromType_Normal = 0,        // 正常进入
    ChatViewFromType_WeChatAlert = 1,       ///通过设置微信、提升亲密度进入
    ChatViewFromType_GuardAngel = 2, // 通过爱神守护进入
    ChatViewFromType_WeChatIntimal = 3, // 通过微信亲密度
};

@class GCChatVoicePlayModel;

@interface TCYGCChatViewModel : NSObject

/** 会话数据 */
@property (nonatomic, strong) GCConversation *conversation;

/** 消息数据 */
@property (nonatomic, strong) NSMutableArray <GCMessage *> *data;

/** 空投队列数据 */
@property (nonatomic, strong) NSMutableArray <GCAirDropMessageContent *> *airDrops;

/** 飘屏通知队列数据 */
@property (nonatomic, strong) NSMutableArray <GCMessage *> *globalNotices;

/** 红包数据 */
@property (nonatomic, strong) NSMutableArray *redPacketArray;

/** 是否轮询红包数据 */
@property (nonatomic, assign) BOOL circleRedPacket;

/** 浏览器的Item数据源 */
@property (nonatomic, strong) NSMutableArray <AFBrowserItem *> *browserItems;

/** 活动列表 */
@property (nonatomic, strong) GCChatActivityListModel *activitys;

/** ChatBar数据源 */
@property (nonatomic, strong) QX9_GCChatBarModel_MY7 *chatBarModel;

/** 点击Cell进入浏览器的IndexPath */
@property (nonatomic, strong) NSIndexPath *browserIndexPath;

/** 记录点击的BrowserItem对应的消息数据的index */
@property (nonatomic, assign) NSInteger   browserSelectedIndex;

/** 当前播放音频msg */
@property (nonatomic, strong) GCChatVoicePlayModel *playVoiceMsg;

/** 回复的消息 */
@property (nonatomic, strong) GCMessage *replyMsg;

/** 需要定位到位置的消息 */
@property (nonatomic, strong) GCMessage *indexMsg;

/** @用户id数组 */
@property (nonatomic, strong) NSMutableArray *atMembersId;

/** 是否置顶消息 */
@property (nonatomic, assign, getter=isToTopMsg) BOOL topTopMsg;

/** 记录是否有收到新消息，有的话离开页面时置为已读 */
@property (nonatomic, assign) BOOL hasNewMsg;

/** 会话聊天页面布局的高度 */
@property (nonatomic, assign) CGFloat chat_H;

/** 会话聊天页面布局的导航高度 */
@property (nonatomic, assign) CGFloat chat_navi_H;


/** 会话聊天页面布局的举报栏目高度 */
@property (nonatomic, assign) CGFloat chat_report_H;

/** 首页滚动聊天的信息 */
@property (nonatomic, strong) GCUserRollChatItem *rollChat;

@property (nonatomic, assign)ChatViewFromType fromType;
/// 构造方法
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)modelWithConversation:(GCConversation *)conversation;

/// 更新更多面板的数据
- (void)updateChatBarMoreItems:(NSArray <QX9_GCChatActivityModel_MY7 *> *)activities;

// 用户详细信息
@property (nonatomic,strong)GCUserDetailModel *userDetail;

@end


@interface GCChatVoicePlayModel : NSObject

@property (nonatomic, strong) GCMessage *playingVoiceMsg;

///播放剩余时间
@property (nonatomic, assign) int64_t leftTime;

///播放状态
@property (nonatomic, assign) NSInteger playStatus;

@property (nonatomic, assign,readonly) int64_t msgId;


+ (instancetype)modelWithMsg:(GCMessage *)msg;

@end
