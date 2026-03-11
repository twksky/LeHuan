//
//  GCAudioRoomPresenter+Cell.m
//  GCRoom
//
//  Created by alfie on 2022/5/5.
//

#import "GCAudioRoomPresenter+Cell.h"
#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Message.h"

@implementation GCAudioRoomPresenter (Cell)


#pragma mark - GCAudioRoomMessageTableViewCellDelegate
/// cell 点击消息气泡
- (void)didSelectedBubbleViewOnMessageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell {
    GCMessage *msg = cell.data;
    // 用户信息弹窗
    if (msg.style.room_showUserInfo) {
        [self showUserInfoView:msg.fromId];
    }
    // 收起键盘
    [self endEditing];
}

/// cell 点击富文本
- (void)messageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell attributeActionWithType:(GCRoomMessageAttributeType)type {
    // 收起键盘
    [self endEditing];
    switch (type) {
            // 分享
        case GCRoomMessageAttributeTypeShare:
            [self shareActionOnMessageCell:cell];
            break;
            
            // 欢迎他/她
        case GCRoomMessageAttributeTypeWelcome:
            [self welcomeActionOnMessageCell:cell];
            break;
            
        default:
            break;
    }
}

- (void)messageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell showUserInfo:(int64_t)userId {
    if (userId != 0) {
        [self showUserInfoView:userId];
    }
    // 收起键盘
    [self endEditing];
}

#pragma mark - 富文本点击
/// 分享
- (void)shareActionOnMessageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell {
    __weak typeof(self) weakSelf = self;
    UIViewController *inviteVc = [GCIMModuleService getMessageForwardVCForAudioRoomInvite:self.roomVm.mode != GCRoomModeFamily selectUserOrFamilyHandler:^(GCUserModel *user, GCFamilyModel *family) {
        if (user) {
            [weakSelf sendShareRoomMessage:user.userId conversationType:(GCConversationTypeChat)];
        } else {
            [weakSelf sendShareRoomMessage:family.familyId conversationType:(GCConversationTypeGroupChat)];
        }
    }];
    [self.viewController.navigationController pushViewController:inviteVc animated:YES];
}

/// 欢迎他/她
- (void)welcomeActionOnMessageCell:(QX9_GCAudioRoomMessageTableViewCell_MY7 *)cell {
    GCMessage *msg = cell.data;
    // 5条欢迎词随机取出一条
    int index = arc4random() % 5;
    NSString *text;
    switch (index) {
        case 0: {
            text = [NSString stringWithFormat:@"来了啊@%@，快来上麦聊天吧！", msg.ext.nickname];
        }
            break;
        case 1: {
            text = [NSString stringWithFormat:@"等你好久了@%@，一起来聊天吧~", msg.ext.nickname];
        }
            break;
        case 2: {
            text = [NSString stringWithFormat:@"@%@ 欢迎来到语聊房~", msg.ext.nickname];
        }
            break;
        case 3: {
            text = [NSString stringWithFormat:@"@%@，别光看着呀，上麦聊聊吧", msg.ext.nickname];
        }
            break;
        default:
            text = [NSString stringWithFormat:@"@%@，想听听你的声音，上麦说说话吧", msg.ext.nickname];
            break;
    }
    [self sendTextMessage:text];
}


#pragma mark - GCAudioRoomTVTableViewCellDelegate

- (void)messageCellDidSelectOnLook:(QX9_GCAudioRoomTVTableViewCell_MY7 *)cell {
    GCLog(@"-------- 点击 去围观");
    GCMessage *msg = cell.data;
    GCTVMessageContent *content = msg.content;
    [GCRoomModuleService enterAudioRoom:content.roomId mode:content.voiceRoomType completion:nil];
}


@end
