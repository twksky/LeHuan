//
//  GCMessageTableViewCell.h
//  GCIM
//
//  Created by alfie on 2022/1/12.
//
//  消息Cell 基类

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCChatViewModel.h>

@class GCMessageTableViewCell;

@protocol GCMessageTableViewCellDelegate <NSObject>

/// cell 点击头像
- (void)didSelectedAvatarImgViewOnMessageCell:(GCMessageTableViewCell *)cell;

/// cell 长按头像
- (void)longpressAvatarImgViewOnMessageCell:(GCMessageTableViewCell *)cell;

/// cell 点击消息气泡
- (void)didSelectedBoxViewOnMessageCell:(GCMessageTableViewCell *)cell;
//心愿
- (void)didSelectedCell:(GCMessageTableViewCell *)cell;

/// cell 长按消息气泡
- (void)messageCell:(GCMessageTableViewCell *)cell longPressGestureActionOnBoxView:(UILongPressGestureRecognizer *)longPressGesture;

/// cell 点击发送失败按钮，重新发送消息
- (void)resendMsgOnMessageCell:(GCMessageTableViewCell *)cell;

/// cell 点击服务端推送富文本消息事件
- (void)messageCell:(GCMessageTableViewCell *)cell tapActionAtServiceTipsModel:(GCServiceTipMessageModel *)model;

/// cell 点击礼物 isshow :NO: alert 礼物弹窗，yes: 送礼弹窗界面
- (void)didSelectedGiftOnMessageCell:(GCMessageTableViewCell *)cell isShowGiftView:(BOOL)isShow;

/// cell 点击回答
- (void)messageCell:(GCMessageTableViewCell *)cell didSelectedQuestionAnswerIndex:(int32_t)index;

/// cell 点击音视频消息
- (void)didSelectedRtcOnMessageCell:(GCMessageTableViewCell *)cell;

/// 弹出赠送礼物弹框
- (void)didSelectShowGiftView:(GCMessageTableViewCell *)cell;

/// rtc Call
- (void)didSelectedRtcOnMessageCell:(GCMessageTableViewCell *)cell withCallType:(GCCallType)calltype;



@end


@interface GCMessageTableViewCell : UITableViewCell

/** 时间 */
@property (nonatomic, strong) UIButton           *timeBtn;

/** indexPath */
@property (nonatomic, strong) NSIndexPath        *indexPath;

/** 消息数据 */
@property (nonatomic, strong) GCMessage          *data;

/** 会话数据 */
@property (nonatomic, weak) GCChatViewModel      *chatVm;

/// 绑定消息
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath;

/// 添加观察者，子类需要去重载
- (void)addObserves;

/** 代理 */
@property (nonatomic, weak) id <GCMessageTableViewCellDelegate> delegate;

@end




