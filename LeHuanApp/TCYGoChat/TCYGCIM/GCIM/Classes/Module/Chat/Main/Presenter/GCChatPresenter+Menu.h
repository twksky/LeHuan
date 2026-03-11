//
//  GCChatPresenter+Menu.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理长按消息的弹出菜单业务逻辑

#import "GCChatPresenter.h"

@interface GCChatPresenter (Menu)

/// 弹出菜单
- (void)alertItems:(GCMessage *)model anchorView:(UIView *)anchorView;

@end



