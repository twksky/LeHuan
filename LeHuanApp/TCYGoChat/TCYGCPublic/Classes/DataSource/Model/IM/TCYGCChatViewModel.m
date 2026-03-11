//
//  GCChatViewModel.m
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import "TCYGCChatViewModel.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@implementation TCYGCChatViewModel

#pragma mark - 构造
+ (instancetype)modelWithConversation:(GCConversation *)conversation {
    GCChatViewModel *vm = GCChatViewModel.new;
    vm.conversation = conversation;
    vm.hasNewMsg = YES;
    if (conversation.type == GCConversationTypeChat) {
        // 单聊，构造固定的chatBar数据
        if (!MWCache.globalConfig.hideFamily) {
            [vm.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeFamilyInvite) title:@"家族邀请" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_familyInvite"]]];
        }
//        [vm.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeGuide) title:conversation.user.gender == GCGenderTypeMale ? @"守护他" : @"守护她" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_guideTA"]]];
        [vm.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypePresentNoble) title:@"赠送贵族" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_presentNoble"]]];
    } else if (conversation.type == GCConversationTypeGroupChat) {
        // 群聊，构造动态的chatBar数据
        [vm.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeDice) title:@"骰子" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_dice"]]];
        [vm.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeFingerGuessing) title:@"猜拳" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_fingerGuessing"]]];
    }
    return vm;
}

/// 更新更多面板的数据
- (void)updateChatBarMoreItems:(NSArray <QX9_GCChatActivityModel_MY7 *> *)activities {
    [self.chatBarModel.moreItems removeAllObjects];
    if (self.conversation.type == GCConversationTypeChat) {
        // 单聊，构造固定的chatBar数据
        if (!MWCache.globalConfig.hideFamily) {
            [self.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeFamilyInvite) title:@"家族邀请" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_familyInvite"]]];
        }
//        [self.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeGuide) title:self.conversation.user.gender == GCGenderTypeMale ? @"守护他" : @"守护她" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_guideTA"]]];
        [self.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypePresentNoble) title:@"赠送贵族" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_presentNoble"]]];
    } else if (self.conversation.type == GCConversationTypeGroupChat) {
        // 群聊，构造动态的chatBar数据
        for (QX9_GCChatActivityModel_MY7 *activity in activities) {
            [self.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithActivity:activity]];
        }
        [self.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeDice) title:@"骰子" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_dice"]]];
        [self.chatBarModel.moreItems addObject:[GCChatBarMoreItem itemWithType:(GCChatBarMoreItemTypeFingerGuessing) title:@"猜拳" image:[GCIMModuleService imageNamed:@"im_chat_chatbar_more_fingerGuessing"]]];
    }
}


#pragma mark - Getter
/// 消息数据源
- (NSMutableArray<GCMessage *> *)data {
    if (!_data) {
        _data = NSMutableArray.array;
    }
    return _data;
}

/// 空投数据源
- (NSMutableArray<GCAirDropMessageContent *> *)airDrops {
    if (!_airDrops) {
        _airDrops = NSMutableArray.array;
    }
    return _airDrops;
}

/// 飘屏消息队列
- (NSMutableArray<GCMessage *> *)globalNotices {
    if (!_globalNotices) {
        _globalNotices = NSMutableArray.array;
    }
    return _globalNotices;
}

/// ChatBar数据源
- (QX9_GCChatBarModel_MY7 *)chatBarModel {
    if (!_chatBarModel) {
        _chatBarModel = QX9_GCChatBarModel_MY7.new;
        _chatBarModel.maxLineItems = (self.conversation.type == GCConversationTypeChat) ? 3 : 4;
    }
    return _chatBarModel;
}

/// 红包数组
- (NSMutableArray *)redPacketArray {
    if (!_redPacketArray) {
        _redPacketArray = [[NSMutableArray alloc] init];
    }
    return _redPacketArray;
}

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
