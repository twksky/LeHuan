//
//  GCDisplayUserView.h
//  GCPublic
//
//  Created by alfie on 2022/4/19.
//
//  展示用户信息的视图，包含：用户头像 - 语聊房角色(族长) - 魅力/土豪等级 - 贵族等级

#import <UIKit/UIKit.h>
#import "GCMessage.h"

@interface QX9_GCDisplayUserView_MY7 : UIView


/// 展示家族语聊房样式
- (void)attachFamilyAudioRoomUserMsg:(GCMessage *)msg;

/// 展示娱乐语聊房样式
- (void)attachPlayAudioRoomUserMsg:(GCMessage *)msg;


@end


