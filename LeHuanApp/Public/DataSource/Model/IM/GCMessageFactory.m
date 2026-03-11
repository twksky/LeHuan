//
//  GCMessageFactory.m
//  GCPublic
//
//  Created by apple on 2022/3/23.
//

#import "GCMessageFactory.h"
#import "GCDataBase.h"
#import "GCDataSource.h"

@implementation GCMessageFactory

#pragma mark - 发送消息
/// 发送被对方拉黑的tips提示消息
+ (void)sendBlockTipsMessageToUser:(int64_t)userId blockFromLocal:(BOOL)blockFromLocal {
    NSMutableArray *sendArray = NSMutableArray.new;
    GCServiceTipMessageModel *model = [GCServiceTipMessageModel new];
    model.text = blockFromLocal ? @"发送失败，您已将对方拉黑" : @"发送失败，对方已将您拉黑";
    [sendArray addObject:model];

    GCServiceTipMessageContent *content = [[GCServiceTipMessageContent alloc] init];
    content.type = GCSystemContentType_Service;
    content.tipsArray = @[sendArray];
    GCMessage *msg = [GCMessage sendMessageWithConversationType:GCConversationTypeChat conversationId:userId content:content];
    [GCDatabase insertMessage:msg updateConversation:YES];
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
}

/// 音视频通话，对方设置免打扰，发送（先送个礼物吧）tips提示消息
+ (void)sendRtcMuteTipsMessageToRemoteUser:(int64_t)remoteUserId {
    
    NSMutableArray *sendArray = NSMutableArray.new;
    GCServiceTipMessageModel *model = [GCServiceTipMessageModel new];
    model.text = @"对方设置了不接受呼叫，先送个礼物吧~";
    [sendArray addObject:model];
        
    NSMutableArray *sendArray2 = NSMutableArray.new;
    GCServiceTipMessageModel *model21 = [GCServiceTipMessageModel new];
    model21.text = @"送礼物";
    model21.linkType = GCSystemContentLinkType_SendGift;
    model21.color = @"FFDF6F";
    model21.targetId = remoteUserId;
    [sendArray2 addObject:model21];

    GCServiceTipMessageContent *content = [[GCServiceTipMessageContent alloc] init];
    content.type = GCSystemContentType_Service;
    content.tipsArray = @[sendArray,sendArray2];
    GCMessage *msg = [GCMessage messageWithConversationType:GCConversationTypeChat conversationId:remoteUserId from:MWCache.user.userId to:remoteUserId content:content];
    [GCDatabase insertMessage:msg updateConversation:YES];
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:msg];
}

@end
