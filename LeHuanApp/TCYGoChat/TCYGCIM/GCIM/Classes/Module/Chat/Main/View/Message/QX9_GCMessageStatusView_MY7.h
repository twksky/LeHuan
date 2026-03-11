//
//  GCMessageStatusView.h
//  GCIM
//
//  Created by alfie on 2022/1/19.
//
//  消息状态视图（发送中转圈，发送失败感叹号，已读，金币消息）

#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

@class GCMessage;

@protocol GCMessageStatusViewDelegate <NSObject>

// 点击发送失败的按钮
- (void)didSelectedFailedBtn;

@end


@interface QX9_GCMessageStatusView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <GCMessageStatusViewDelegate>   delegate;

/// 绑定消息
- (void)attachData:(GCMessage *)data;

@end


