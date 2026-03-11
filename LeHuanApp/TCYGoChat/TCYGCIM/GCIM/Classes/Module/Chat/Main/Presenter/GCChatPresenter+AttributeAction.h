//
//  GCChatPresenter+AttributeAction.h
//  GCIM
//
//  Created by xqh on 2022/2/17.
//
// 系统消息 - 富文本链接点击事件


#import "GCChatPresenter.h"


@interface GCChatPresenter (AttributeAction)

- (void)attributeActionWithModel:(GCServiceTipMessageModel *)model message:(GCMessage *)msg;

@end

