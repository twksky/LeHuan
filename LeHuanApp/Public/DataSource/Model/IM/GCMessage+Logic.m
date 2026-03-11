//
//  GCMessage+Logic.m
//  GCPublic
//
//  Created by apple on 2022/4/20.
//

#import "GCMessage+Logic.h"

#import "GCGiftModel.h"
#import "GCPublic.h"
#import "GCDataBase.h"
#import "SDImageCache.h"



@implementation GCMessage (Logic)

#pragma mark - 消息初始化配置
- (void)_init {
    // 配置房间消息-删除了

    // 配置其他消息
    _isSender = (self.fromId == MWCache.user.userId);
    _shouldSaveToDatabase = YES;
    if (self.sender.isOfficeAccount) _isRead = NO;
    switch (self.msgType) {
            
            // 亲密度变化通知，不展示角标，不展示UI，不存数据库
        case GCMessageType_ReceivedIntimacyUpdate:
        case GCMessageType_System10002:
            self.isRead = YES;
            _shouldSaveToDatabase = NO;
            break;
            
            // 系统通知消息，不展示角标，不展示UI
        
        case GCMessageType_System10000:
        case GCMessageType_MomentNotify:
        case GCMessageType_RtcNotify:
            self.isRead = YES;
            break;
            
            // 谁看过我
        case GCMessageType_MineLookMe:
            self.isRead = YES;
            _latestMsgEnable = YES;
            self.conversationId = GCConversationId_Visitor;
            self.conversationType = GCConversationTypeChat;
            break;
            

            // 系统提示消息
        case GCMessageType_System:
        case GCMessageType_System10001:
//            if (/*self.contentType == GCSystemContentType_HeartBeat ||*/
//                self.contentType == GCSystemContentType_Cupid) {
//                // 心动消息，展示UI
//                self.displayMsgEnable = self.latestMsgEnable = YES;
//            } else
            if(self.contentType == GCSystemContentType_Service && self.fromId >0){
                // 主要是 邀请设置WX联系方式消息
                self.displayMsgEnable = self.latestMsgEnable = YES;
            }else {
                // 其他消息，只展示在聊天页面的UI，不展示在会话
                self.isRead = YES;
                self.displayMsgEnable = YES;
            }
            break;
            
            // 小助手系统消息，展示UI，展示角标
        case GCMessageType_System1000: {
            // 封禁消息只有半封禁才需要展示
            if (self.contentType == GCSystemContentType_AccountBanned) {
                GCSystemMessageContent *content = self.content;
                GCAccountStatus status = (GCAccountStatus)([[content.payload valueForKey:@"status"] longLongValue]);
                if (status != GCAccountStatusActivePartBan) break;
            }
            self.displayMsgEnable = self.latestMsgEnable = YES;
            if (!self.isSender) self.badge = 1;
        }
            break;

        case GCMessageType_AudioMatch:
        case GCMessageType_VideoMatch:
        case GCMessageType_NewMatchMsg:
        case GCMessageType_TerminaMatchMsg:{
            _shouldSaveToDatabase = NO;
            self.displayMsgEnable = NO;
        }
            break;
        
            // 音视频消息，只有结束消息才需要展示和存数据库
        case GCMessageType_RtcAudio:
        case GCMessageType_RtcVideo:{
            GCRtcMessageContent *content = self.content;
            if (content.event < GCRtcEventHangup) {
                _shouldSaveToDatabase = NO;
                self.displayMsgEnable = self.latestMsgEnable = NO;
                break;
            }
            self.displayMsgEnable = self.latestMsgEnable = YES;
            // 漏接电话需要记录角标
            if (!content.isCaller && content.isMissCall) self.badge = 1;
        }
            break;
            
            // 礼物、红包消息
        case GCMessageType_Gift:
            break;

            // 其他消息添加角标
        default:
            self.displayMsgEnable = self.latestMsgEnable = YES;
            if (!self.isSender) self.badge = 1;
            break;
    }

    if (!self.isRead && self.isSender) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedMessageReadNotification:) name:GCNotification_DidReceivedReadMessage object:nil];
    }
}

#pragma mark - 房间消息富文本

#pragma mark - 金币消息过期监听
/// 监听金币消息的过期事件
- (void)observePointExpiredIfNeeded {
    // 不展示积分
    if (!self.style.showBottom || !MWCache.userSetting.common.showPoint) return;
    // 未回复状态
    if (!self.realPoint) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updatePointExpired) name:GCNotification_NeedsUpdatePointExpiredStatus object:nil];
    }
}

/// 更新过期状态
- (void)updatePointExpired {
    // 已过期
    LHLog(@"pointExpireTime:%@",@(self.pointExpireTime));
    LHLog(@"NSDate.date.timeIntervalSince1970 * 1000:%@",@(NSDate.date.timeIntervalSince1970 * 1000));
    LHLog(@"realPoint:%@",self.realPoint);
    if (NSDate.date.timeIntervalSince1970 * 1000 > self.pointExpireTime) {
        if (!self.realPoint) {
            self.realPoint = @"0";
        }
        [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_NeedsUpdatePointExpiredStatus object:nil];
    }
}

@end
