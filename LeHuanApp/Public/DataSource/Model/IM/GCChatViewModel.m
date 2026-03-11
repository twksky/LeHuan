//
//  GCChatViewModel.m
//  GCPublic
//
//  Created by apple on 2022/1/18.
//

#import "GCChatViewModel.h"

@implementation GCChatViewModel

#pragma mark - 构造
+ (instancetype)modelWithConversation:(GCConversation *)conversation {
    GCChatViewModel *vm = GCChatViewModel.new;
    vm.conversation = conversation;
    vm.hasNewMsg = YES;
    return vm;
}

#pragma mark - Getter
/// 消息数据源
- (NSMutableArray<GCMessage *> *)data {
    if (!_data) {
        _data = NSMutableArray.array;
    }
    return _data;
}

/// 飘屏消息队列
- (NSMutableArray<GCMessage *> *)globalNotices {
    if (!_globalNotices) {
        _globalNotices = NSMutableArray.array;
    }
    return _globalNotices;
}

///// ChatBar数据源
//- (QX9_GCChatBarModel_MY7 *)chatBarModel {
//    if (!_chatBarModel) {
//        _chatBarModel = QX9_GCChatBarModel_MY7.new;
//        _chatBarModel.maxLineItems = (self.conversation.type == GCConversationTypeChat) ? 3 : 4;
//    }
//    return _chatBarModel;
//}

/// 聊天页面高度
- (CGFloat)chat_H {
    if (_chat_H == 0) {
        _chat_H = UIScreen.mainScreen.bounds.size.height;
    }
    return _chat_H;
}

/// 聊天页面导航栏高度
- (CGFloat)chat_navi_H {
    if (_chat_navi_H == 0) {
        _chat_navi_H = NaviBar_H;
    }
    return _chat_navi_H;
}

- (CGFloat)chat_report_H {
    if (_chat_report_H == 0) {
        _chat_report_H = 35;
    }
    return _chat_report_H;
}

@end


@implementation GCChatVoicePlayModel

+ (instancetype)modelWithMsg:(GCMessage *)msg {
    if (msg && msg.msgType == GCMessageType_Voice) {
        GCVoiceMessageContent *content = msg.content;
        GCChatVoicePlayModel *model = [GCChatVoicePlayModel new];
        model.playingVoiceMsg = msg;
        model.leftTime = content.duration;
        return model;
    }
    return nil;
}

- (int64_t)msgId {
    return self.playingVoiceMsg.msgId;
}

@end
