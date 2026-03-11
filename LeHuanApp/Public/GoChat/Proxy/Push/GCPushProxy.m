//
//  GCPushProxy.m
//  GCPublic
//
//  Created by apple on 2022/3/7.
//

#import "GCPushProxy.h"
#import <AVFoundation/AVFoundation.h>


#import <UserNotifications/UserNotifications.h>
#import "GCDatabase.h"
#import "GCMessage.h"
#import "GCSettingModel.h"
#import "GCDataSource.h"
#import "GCPushView.h"


@interface GCPushProxy () <GCPushViewDelegate>

@end

@implementation GCPushProxy

#pragma mark - 收到消息，构造推送
- (void)pushLocalNotificationWithReceivedMsg:(GCMessage *)msg {

    // 过滤非单聊和小助手、小秘书
    if (msg.conversationType != GCConversationTypeChat) return;
    if (msg.fromId == MWCache.globalConfig.secretary.userId) return;
    if (msg.fromId == MWCache.globalConfig.helper.userId) {
        [self pushNotification:msg];
        return;
    }
//    if (msg.contentType == GCSystemContentType_HeartBeat) return;
    TAUserModel *user = msg.sender;
    if (user.nickname.length) {
        [self pushNotification:msg];
    } else {
        // 第一次用户信息可能是空的，先去请求数据再发送推送
        [[[GCApi new] makeSuccessHandler:^(MWResponseModel *response) {
            [self pushNotification:msg];
        }] getUserInfoDetailWithUserId:user.userId access:NO];
    }
}

/// 构造推送
- (void)pushNotification:(GCMessage *)msg {
    if (UIApplication.sharedApplication.applicationState == UIApplicationStateActive) {
        // 前台活跃状态下，发送应用内推送
        [self pushInAppNotificationWithReceivedMsg:msg];
    } else {
        // 后台状态发送本地推送
        [self pushLocalNotification:msg];
    }
}


#pragma mark - 本地推送
/// 构造本地推送
- (void)pushLocalNotification:(GCMessage *)msg {
    // 未开启新消息通知，则过滤
    GCSettingModel *model = MWCache.userSetting;
    if (!model.nty.getNewMsgSwitch) return;
    NSString *title = @"LeHuan";
    NSString *body;
    NSString *receiveMessage = [NSString stringWithFormat:@"收到一条%@消息",@"LeHuan"];
    NSString *sound = @"default";
    TAUserModel *user = [GCDatabase getUserWithId:msg.fromId];
    if (msg.fromId == MWCache.globalConfig.helper.userId) {
        user = MWCache.globalConfig.helper;
    }
    NSString *nickname = user.disPlayName ?: @"";
    
    switch (msg.msgType) {
            // 文本消息
        case GCMessageType_Text:
        case GCMessageType_At:
        case GCMessageType_Assistant: {
            if (model.nty.msgDetail) {
                body = [NSString stringWithFormat:@"%@发来[%@]", nickname, msg.displayContent];
            } else {
                body = receiveMessage;
            }
        }
            break;
            // 图片
        case GCMessageType_Image: {
            if (model.nty.msgDetail) {
                body = [NSString stringWithFormat:@"%@给你发来一张图片", nickname];
            } else {
                body = receiveMessage;
            }
        }
            break;
            // 语音
        case GCMessageType_Voice: {
            if (model.nty.msgDetail) {
                body = [NSString stringWithFormat:@"%@给你发来一段语音", nickname];
            } else {
                body = receiveMessage;
            }
        }
            break;
            // 视频
        case GCMessageType_Video: {
            if (model.nty.msgDetail) {
                body = [NSString stringWithFormat:@"%@给你发来一段视频", nickname];
            } else {
                body = receiveMessage;
            }
        }
            break;
            // 回复消息
        case GCMessageType_Reply: {
            if (model.nty.msgDetail) {
                GCReplyMessageContent *content = msg.content;
                if (content.replyType == GCMessageType_Text ||
                    content.replyType == GCMessageType_At) {
                    GCTextMessageContent *replyContent = [GCTextMessageContent yy_modelWithJSON:content.replyContent];
                    body = [NSString stringWithFormat:@"%@发来[%@]", nickname, replyContent.text];
                } else {
                    body = [NSString stringWithFormat:@"%@发来回复", nickname];
                }
            } else {
                body = receiveMessage;
            }
        }
            break;
            // 礼物消息
        case GCMessageType_Gift: {
            if (model.nty.msgDetail) {
                body = [NSString stringWithFormat:@"%@给你发来礼物", nickname];
            } else {
                body = receiveMessage;
            }
        }
            break;
            // 问答消息
            // 语音通话消息
        case GCMessageType_RtcAudio:
        {
            GCRtcMessageContent *content = msg.content;
            if (content.event == GCRtcEventInvite) {
                if (model.nty.msgDetail) {
                    sound = @"rtc_push.caf";
                    body = [NSString stringWithFormat:@"%@邀请你语音通话", nickname];
                } else {
                    body = receiveMessage;
                }
            } else {
                return;
            }
        }
            break;
            // 视频通话消息
        case GCMessageType_RtcVideo:
        {
            GCRtcMessageContent *content = msg.content;
            if (content.event == GCRtcEventInvite) {
                if (model.nty.msgDetail) {
                    sound = @"rtc_push.caf";
                    body = [NSString stringWithFormat:@"%@邀请你视频通话", nickname];
                } else {
                    body = receiveMessage;
                }
            } else {
                return;
            }
        }
            break;

            // 其他消息及无法识别消息，不展示推送
        default:
            switch (msg.contentType) {
                    // 心动消息
                    return;
                default:
                    break;
            }
            return;
    }
    // 发送本地推送
    [self pushLocalNotificationWithTitle:title body:body sound:sound identifier:[NSString stringWithFormat:@"%lld", msg.msgId] userInfo:msg.yy_modelToJSONObject];
}

/// 发送本地推送
- (void)pushLocalNotificationWithTitle:(NSString *)title body:(NSString *)body sound:(NSString *)sound identifier:(NSString *)identifier userInfo:(NSDictionary *)userInfo {
    
    if (@available(iOS 10.0, *)) {
        [UNUserNotificationCenter.currentNotificationCenter requestAuthorizationWithOptions:(UNAuthorizationOptionSound) completionHandler:^(BOOL granted, NSError * _Nullable error) {
            if (granted) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    UNMutableNotificationContent *content = [[UNMutableNotificationContent alloc] init];
                    content.title = title;
                    content.body = body;
                    content.userInfo = userInfo;
                    content.sound = [UNNotificationSound soundNamed:sound];
                    UNTimeIntervalNotificationTrigger *trigger = [UNTimeIntervalNotificationTrigger triggerWithTimeInterval:[[NSDate dateWithTimeIntervalSinceNow:0.1] timeIntervalSinceNow] repeats:NO];
                    UNNotificationRequest *notificationRequest = [UNNotificationRequest requestWithIdentifier:identifier content:content trigger:trigger];
                    [UNUserNotificationCenter.currentNotificationCenter addNotificationRequest:notificationRequest withCompletionHandler:^(NSError * _Nullable error) {
                        if (error) {
                            LHLog(@"本地通知出错%@", [error localizedDescription]);
                        }
                    }];
                });
            }
        }];
    } else {
        UILocalNotification *notification = UILocalNotification.new;
        notification.alertTitle = title;
        notification.alertBody = body;
        notification.userInfo = userInfo;
        notification.soundName = sound.length ? sound : UILocalNotificationDefaultSoundName;
        notification.fireDate = [NSDate dateWithTimeIntervalSinceNow:0];
        [[UIApplication sharedApplication] scheduleLocalNotification:notification];
    }
}


#pragma mark - 应用内推送
/// 前台收到线上消息，发送应用内推送
- (void)pushInAppNotificationWithReceivedMsg:(GCMessage *)msg {

    GCSettingModel *model = MWCache.userSetting;
    // 未开启顶部推送，则过滤
    if (!model.nty.topMsg) return;
    // 过滤不支持的消息类型
    id displayContent = [self displayContentWithMsg:msg];
    if (!displayContent) return;
    
//    GCPushView *pushView = GCPushView.new;
//    pushView.delegate = self;
//    pushView.frame = CGRectMake(16, -NaviBar_H - 68, Screen_W - 32, 68);
//    [pushView attachMsg:msg displayContent:displayContent];
//    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:pushView alertOption:(MWAlerterOptionTop) hideWhenTouchOutside:NO];
//    maker.style.offset = CGPointMake(0, NaviBar_H);
//    maker.style.backgroundColor = nil;
//    maker.style.animationDuration = 0.5;
//    maker.responseTouchOutside = NO;
//    maker.alerterId = msg.msgId;
//    maker.level = GCViewLevel_PushView;
//    [MWAlerter alertMaker:maker];
//    
//    // 3秒后隐藏弹窗
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [MWAlerter hideAlerterId:msg.msgId];
//    });
//    if (model.nty.shake) [GoChat.audioSessionProxy vibrate]; // 震动提示
//    if (model.nty.voice) AudioServicesPlaySystemSound(1007); // 声音提示
}

/// 消息展示
- (id)displayContentWithMsg:(GCMessage *)msg {
    //

    switch (msg.msgType) {
            // 文本消息、回复消息、图片、语音、视频、动态私信
        case GCMessageType_Text:
        case GCMessageType_Image:
        case GCMessageType_Voice:
        case GCMessageType_Video:
        case GCMessageType_Reply:
        case GCMessageType_Assistant: {
            return msg.displayContent;
        }
            // 礼物
        case GCMessageType_Gift: {
            return @"GCMessageType_Gift";
        }
            
            // 其他
        default:
            switch (msg.contentType) {
                    // 心动消息
                default:
                    break;
            }
            return nil;
    }
}


#pragma mark - GCPushViewDelegate
- (void)pushView:(GCPushView *)pushView tapActionWithType:(GCPushType)pushType data:(id)data {
    
    switch (pushType) {
            // 聊天消息类型，点击后跳转到聊天页面
        case GCPushTypeChatMsg: {
            GCMessage *msg = data;
            //点进进入
        }
            break;
            
        default:
            break;
    }

}


@end
