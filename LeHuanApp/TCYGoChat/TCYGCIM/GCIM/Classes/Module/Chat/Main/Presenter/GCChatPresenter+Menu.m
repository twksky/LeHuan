//
//  GCChatPresenter+Menu.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "GCChatPresenter+Menu.h"
#import "GCChatPresenter+Message.h"
#import <MWAlerter/MWAlerter.h>
#import "QX9_GCMessageForwardViewController_MY7.h"

@implementation GCChatPresenter (Menu)

#pragma mark - 弹出菜单
- (void)alertItems:(GCMessage *)model anchorView:(UIView *)anchorView {
    
    // 构造通用Item
    MWMenuItem *deleteItem = [MWMenuItem itemWithTitle:@"删除" image:nil target:self selector:@selector(deleteItemAction:) userInfo:model];
    MWMenuItem *recallItem = [MWMenuItem itemWithTitle:@"撤回" image:nil target:self selector:@selector(recallItemAction:) userInfo:model];
    MWMenuItem *forwardItem = [MWMenuItem itemWithTitle:@"转发" image:nil target:self selector:@selector(forwardItemAction:) userInfo:model];
    MWMenuItem *reportItem = [MWMenuItem itemWithTitle:@"举报" image:nil target:self selector:@selector(reportItemAction:) userInfo:model];
        
    // 根据消息类型，添加Item
    NSMutableArray *items = NSMutableArray.array;
    switch (model.msgType) {
            // 文本消息、回复消息
        case GCMessageType_Text:
        case GCMessageType_Reply:
        case GCMessageType_At: {
            // 复制仅支持文字
            NSString *displayContent = model.displayContent;
            if (displayContent.length) {
                [items addObject:[MWMenuItem itemWithTitle:@"复制" image:nil target:self selector:@selector(copyItemAction:) userInfo:model]];
            }
            [items addObject:deleteItem];
            if (model.recallEnable) [items addObject:recallItem];
            if (model.status == GCMessageStatusSuccess) {
                [items addObject:forwardItem];
                // 回复仅支持文字
                [items addObject:[MWMenuItem itemWithTitle:@"回复" image:nil target:self selector:@selector(replyItemAction:) userInfo:model]];
                if (!model.isSender) [items addObject:reportItem];
            }
        }
            break;
            
            // 图片消息
        case GCMessageType_Image:{
            [items addObject:deleteItem];
            if (model.recallEnable) [items addObject:recallItem];
            if (model.status == GCMessageStatusSuccess) {
                [items addObject:forwardItem];
                if (!model.isSender) [items addObject:reportItem];
            }
        }
            break;
        case GCMessageType_Image_fen:{
            [items addObject:deleteItem];
            if (model.recallEnable) [items addObject:recallItem];
            if (model.status == GCMessageStatusSuccess) {
                if (!model.isSender) [items addObject:reportItem];
            }
        }
            break;
        case GCMessageType_wish:{
            [items addObject:deleteItem];
        }
            break;
            
        case GCMessageType_levelup:{
            [items addObject:deleteItem];
        }
            break;

            // 视频消息
        case GCMessageType_Video: {
            [items addObject:deleteItem];

            switch (model.reviewStatus) {
                    // 审核中、审核不通过
                case GCMessageReviewStatusReviewing:
                case GCMessageReviewStatusDisapproved:
                    break;
                    // 审核通过或不需要审核
                default: {
                    if (model.status == GCMessageStatusSuccess) {
                        if (model.recallEnable) [items addObject:recallItem];
                        [items addObject:forwardItem];
                        if (!model.isSender) [items addObject:reportItem];
                    }
                }
                    break;
            }
        }
            break;
            
            // 语音消息
        case GCMessageType_Voice: {
            [items addObject:deleteItem];
            if (model.recallEnable) [items addObject:recallItem];
            if (model.status == GCMessageStatusSuccess) {
                if (!model.isSender) [items addObject:reportItem];
            }
        }
            break;

            // 问答消息、空投、动态私信、家族邀请、赠送贵族消息，添加删除按钮
        case GCMessageType_QuestionAnswer:
        case GCMessageType_AirDrop:
        case GCMessageType_Moment:
        case GCMessageType_FamilyInvite:
        case GCMessageType_InviteFriendJoinRoom:
        case GCMessageType_InviteFriendJoinPlayRoom:
        case GCMessageType_PresentNobel:
        case GCMessageType_FingerGuessing:
        case GCMessageType_AudioMatch:
        case GCMessageType_VideoMatch:
        case GCMessageType_RtcAudio:
        case GCMessageType_RtcVideo:
        case GCMessageType_RtcInvite:
        case GCMessageType_AudioEnergy:
        case GCMessageType_VideoEnergy:
        case GCMessageType_Gift:
        case GCMessageType_Dice: {
            [items addObject:deleteItem];
        }
            break;
                     
            // 其他消息
        default: {
            // 系统消息判断 contentType
            switch (model.contentType) {
                    // 心动消息
                case GCSystemContentType_HeartBeat:
                    if (model.status == GCMessageStatusSuccess) {
                        [items addObject:[MWMenuItem itemWithTitle:@"复制" image:nil target:self selector:@selector(copyItemAction:) userInfo:model]];
                    }
                    break;
                    // 其他消息不响应
                default:
                    return;
            }
            // 添加删除
            [items addObject:deleteItem];
        }
            break;
    }
    
    // 构造Style
    MWMenuStyle *style = MWMenuStyle.new;
    style.backgroundColor = GCColor_Text1;
    style.cornerRadius = 8.f;
    style.font = GCFont_Regular(14);
    style.itemSize = CGSizeMake(48, 36);
    style.itemSpacing = 0.f;
    style.offset = CGPointMake(0, 10);
    style.lineInsets = 10;
    style.lineColor = [UIColor.whiteColor colorWithAlphaComponent:0.2];
    [MWAlerter alertMenuItems:items style:style anchorView:anchorView];
}


#pragma mark - 菜单点击事件
/// 复制
- (void)copyItemAction:(MWMenuItem *)item {
    GCMessage *msg = item.userInfo;
    NSString *displayContent = msg.displayContent;
    if (displayContent.length) {
        UIPasteboard.generalPasteboard.string = displayContent;
        MWToast.showMsg(@"已复制到剪贴板");
    }
}

///  删除消息
- (void)deleteItemAction:(MWMenuItem *)item {
    [self deleteMessage:item.userInfo];
}

///  撤回消息
- (void)recallItemAction:(MWMenuItem *)item {
    [self recallMessage:item.userInfo];
}

///  举报消息
- (void)reportItemAction:(MWMenuItem *)item {
    [self reportMessage:item.userInfo];
}

/// 回复消息
- (void)replyItemAction:(MWMenuItem *)item {
    self.chatVm.replyMsg = item.userInfo;
}

/// 转发消息
- (void)forwardItemAction:(MWMenuItem *)item {
    GCMessage *msg = item.userInfo;
    GCMessageContent *content = msg.content;
    if (content.msgType == GCMessageType_Reply) {
        GCReplyMessageContent *contentR = msg.content;
        if (contentR.replyType == GCMessageType_Text ||
            contentR.replyType == GCMessageType_At) {
            GCTextMessageContent *textContent = [GCTextMessageContent yy_modelWithJSON:contentR.replyContent];
            content = textContent;
        }
    } else if (content.msgType == GCMessageType_At) {
        GCATMessageContent *contentAt = msg.content;
        content = [GCMessageContent contentWithText:contentAt.text];
    }
    [GCIMModuleService forwardMessage:content currentConversation:self.chatVm.conversation];
//    ctl.forwardMsg = msg.content;
//    WeakSelf(self);
//    ctl.selectUserOrFamilyHandler = ^(GCUserModel *user, GCFamilyModel *family) {
//        GCConversation *conversation;
//        if (user) {
//            conversation = [GCConversation conversationWithUser:user];
//        } else if (family) {
//            conversation = [GCConversation conversationWithId:family.familyId type:GCConversationTypeGroupChat];
//            conversation.family = family;
//        }
//        
//        if (!conversation) {
//            return;
//        }
//        
//        GCMessageContent *content = msg.content;
//        GCMessage *message = [GCMessage sendMessageWithConversationType:conversation.type conversationId:conversation.conversationId content:content];
//        if (conversation.conversationId == weakself.chatVm.conversation.conversationId && conversation.type == weakself.chatVm.conversation.type) {
//            [weakself sendMessage:message progress:nil];
//            [weakself.viewController.navigationController popViewControllerAnimated:YES];
//        } else {
//            [GCApi.new sendMessage:message progress:nil completion:^(MWResponseModel *response) {
//                if (response.isSuccess) {
//                    // 发送成功，更新亲密度
//            //        [weakSelf pollingIntimacyIfPossible:YES];
//                } else {
//                    // 发送失败
//                    MWToast.showMsg(response.msg);
//                }
//            }];
//            UIViewController *ctl = [GCIMModuleService getChatViewControllerWithConversationId:conversation.conversationId type:conversation.type];
//            [weakself.viewController.navigationController pushViewController:ctl animated:YES];
//            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//                UINavigationController *nav = [GoChat currentVc].navigationController;
//                NSMutableArray *ctls = [NSMutableArray arrayWithArray:nav.viewControllers];
//                if (ctls.count < 3) {
//                    return;
//                }
//                [ctls removeObjectsInRange:NSMakeRange(1, ctls.count-2)];
//                nav.viewControllers = ctls;
//            });
//        }
//    };
//    [self.viewController.navigationController pushViewController:ctl animated:YES];
}




@end
