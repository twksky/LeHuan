//
//  GCChatBar.h
//  GCIM
//
//  Created by alfie on 2022/1/12.
//
//  聊天页面底部工具栏

#import <UIKit/UIKit.h>
#import <GCPublic/GCChatViewModel.h>
#import "GCChatBarHeadView.h"

@class QX9_GCChatBar_MY7,GCGiftModel;

#pragma mark - ChatBar的状态类型
typedef NS_ENUM(NSInteger, GCChatBarStatus) {
    GCChatBarStatusNormal,         ///< 默认，收起键盘状态
    GCChatBarStatusKeyboard,       ///< 键盘弹起，输入中状态
    GCChatBarStatusVoice,          ///< 输入表情状态
    GCChatBarStatusGift,           ///< 展示礼物状态
    GCChatBarStatusEmoji,          ///< 输入表情状态
    GCChatBarStatusMore,           ///< 展示更多状态
};


@protocol GCChatBarDelegate <NSObject>

/// chatBar 状态变化回调
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar didChangeStatus:(GCChatBarStatus)status;

/// chatBar Frame变化回调
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar didChangeFrame:(CGRect)frame;

/// 发送文本消息
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar sendTextMessage:(NSString *)text;

/// 发送语音消息
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar sendVoiceMessage:(NSString *)filePath duration:(int)duration;

/// 点击礼物按钮
- (void)giftActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;
//实物
- (void)giftActionOnShitiBarChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击红包按钮
- (void)redPacketActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击常用语按钮
- (void)commonExpressionActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;
//实物按钮
- (void)shiwuActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击发送图片按钮
- (void)imageActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击问答按钮
- (void)questionAnswerActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;
/// 心愿
- (void)wishActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击音视频按钮
- (void)rtcActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击空投按钮
- (void)airDropActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 点击更多按钮
- (void)moreActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 单聊 - 点击更多 - 家族邀请
- (void)familyInviteActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 单聊 - 点击更多 - 守护他
- (void)guideActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 单聊 - 点击更多 - 赠送贵族
- (void)presentNobelActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 群聊 - 点击更多 - 骰子
- (void)diceActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 群聊 - 点击更多 - 猜拳
- (void)fingerGuessingActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar;

/// 群聊 - 点击更多 - 活动
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar didSelectedActivityItem:(GCChatBarMoreItem *)item;

@end


@interface QX9_GCChatBar_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCChatBarDelegate> delegate;

/** GCChatBar状态 */
@property (nonatomic, assign) GCChatBarStatus      chatBarStatus;

/** ViewModel */
@property (nonatomic, strong) GCChatViewModel      *chatVm;


- (CGFloat)chatBar_H;

- (CGFloat)chatBarHeader_H;

/// 清空输入内容
- (void)clearInputText;

/// 输入框添加内容
- (void)insertText:(NSString *)text;

/// 更新更多面板
- (void)updateMoreView;

- (void)addAtMemberWithUser:(GCUserModel *)user;

- (GCChatBarHeadView *)barHeaderView;

@end



