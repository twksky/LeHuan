//
//  GCAudioRoomChatScreen.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  语音房-公屏

#import <UIKit/UIKit.h>

@class QX9_GCAudioRoomChatScreen_MY7;

@protocol QX9_GCAudioRoomChatScreenDelegate_MY7 <NSObject>

/// 点击新消息按钮
- (void)newMsgActionOnChatScreen:(QX9_GCAudioRoomChatScreen_MY7 *)chatScreen;

@end


@interface QX9_GCAudioRoomChatScreen_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomChatScreenDelegate_MY7>            delegate;

/** tableView */
@property (nonatomic, strong) UITableView       *tableView;

/** 透明渐变层 */
@property (nonatomic, strong) UIView            *gradientView;

/// 展示/隐藏 新消息提示按钮
- (void)showNewMsgBtn:(BOOL)show;

@end



