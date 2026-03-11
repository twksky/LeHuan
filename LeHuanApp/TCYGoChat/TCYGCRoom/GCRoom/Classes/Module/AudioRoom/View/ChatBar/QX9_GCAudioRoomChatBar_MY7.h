//
//  GCAudioRoomChatBar.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//  语音房底部聊天工具栏

#import <UIKit/UIKit.h>
#import "GCAudioRoomViewModel.h"

@class QX9_GCAudioRoomChatBar_MY7, QX9_GCInputView_MY7;

@protocol QX9_GCAudioRoomChatBarDelegate_MY7 <NSObject>

/// chatBar 状态变化回调
- (void)chatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar didChangeStatus:(GCAudioRoomChatBarStatus)status;

/// chatBar Frame变化回调
- (void)chatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar didChangeFrame:(CGRect)frame;

/// 发送文本消息
- (void)chatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar sendTextMessage:(NSString *)text;

/// 点击输入框
- (void)inputActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

/// 点击表情
- (void)emojiActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

/// 点击礼物
- (void)giftActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

/// 点击静音
- (void)muteActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

/// 点击上下麦
- (void)micActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

/// 点击上麦申请列表
- (void)onMicRequestsActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

/// 点击更多（房间设置）
- (void)moreActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar;

@end

@interface QX9_GCAudioRoomChatBar_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomChatBarDelegate_MY7> delegate;

/** 状态 */ 
@property (nonatomic, assign) GCAudioRoomChatBarStatus status;

/** 是否允许弹出键盘 */
@property (nonatomic, assign) BOOL            keyboardEnable;

/** 键盘弹起时展示的输入框 */
@property (nonatomic, strong) QX9_GCInputView_MY7  *inputView;

/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;

/// 设置输入框内容
- (void)setInputText:(NSString *)inputText;

/// 获取输入框内容
- (NSString *)inputText;

@end



