//
//  GCMessageTrackHelper.m
//  AFBrowser
//
//  Created by pst on 2022/4/22.
//

#import "QX9_GCMessageTrackHelper_MY7.h"
#import "GCMessage.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>

@implementation QX9_GCMessageTrackHelper_MY7

// 创建会话埋点
+ (void)trackCreateConversation:(GCConversation *)conversation {
    dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
        
        GCMessage *firstMsg = [GCDatabase getFirstMessageWithConversationId:conversation.conversationId type:conversation.type];
        if (!firstMsg) {
            return;
        }
        NSString *createTypeString = @"";
        switch (firstMsg.msgType) {
            case GCMessageType_Text:
            {
                switch (firstMsg.source) {
                    case GCMessageSource_Accost:
                    {
                        createTypeString = @"搭讪";
                    }
                        break;
                    case GCMessageSource_Comm:
                    {
                        createTypeString = @"常用语";
                    }
                        break;
                    case GCMessageSource_IceBreaker:
                    {
                        createTypeString = @"破冰语";
                    }
                        break;
                    default:
                    {
                        createTypeString = @"私信";
                    }
                        break;
                }
            }
                break;
            case GCMessageType_Image:
            {
                createTypeString = @"发送图片";
                break;
            }
            case GCMessageType_Image_fen:
            {
                createTypeString = @"发送阅后即焚图片";
            }
                break;
            case GCMessageType_wish:
            {
                createTypeString = @"发送心愿单";
            }
                break;
            case GCMessageType_levelup:
            {
                createTypeString = @"亲密度升级";
            }
                break;
            case GCMessageType_Gift:
            {
                createTypeString = @"送礼物";
            }
                break;
            case GCMessageType_Voice:
            {
                createTypeString = @"发送语音";
            }
                break;
            case GCMessageType_Video:
            {
                createTypeString = @"发送视频";
            }
                break;
            case GCMessageType_Redpacket:
            {
                createTypeString = @"发送红包";
            }
                break;
            case GCMessageType_QuestionAnswer:
            {
                createTypeString = @"发送问答";
            }
                break;
                
            case GCMessageType_PresentNobel:
            {
                createTypeString = @"赠送贵族";
            }
                break;
                
            case GCMessageType_FamilyInvite:
            {
                createTypeString = @"邀请加入家族";
            }
                break;
                
            case GCMessageType_Moment:
            {
                createTypeString = @"动态转私信";
            }
                break;
                
            default:
                break;
        }

        if (firstMsg.isSender) {
            if (createTypeString.length) {
            }
            [[GCApi new] eventReportWithEvent:GCEventType_create_conversation targetId:conversation.conversationId];
        } else {
            if (firstMsg.source != GCMessageSource_Cupid && createTypeString.length) {
                ///需过滤爱神消息
            }
        }
    });
}
@end
