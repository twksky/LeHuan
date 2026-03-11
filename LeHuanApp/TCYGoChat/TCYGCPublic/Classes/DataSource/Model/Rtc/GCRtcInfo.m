//
//  GCRtcInfo.m
//  GCPublic
//
//  Created by alfie on 2022/2/26.
//

#import "GCRtcInfo.h"
#import "GCIMModuleService.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>

@implementation GCRtcInfo

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"audioMute" : @"audioIsDnd",
        @"videoMute" : @"videoIsDnd",
        @"localCoin" : @[@"coinAsset", @"currentCoin"],
        @"audioCoin" : @[@"audioCallPerMinuteCostCoin", @"coin"],
        @"videoCoin" : @"videoCallPerMinuteCostCoin",
        @"videoRecommendCoin" : @"videoRecommendCallPerMinuteCostCoin",
        @"localEnergy" : @"energyAsset",
        @"audioEnergy" : @"audioCallPerMinuteCostEnergy",
        @"videoEnergy" : @"videoCallPerMinuteCostEnergy",
        @"audioIncome" : @"audioCallPerMinutePointIncome",
        @"videoIncome" : @"videoCallPerMinutePointIncome",
        @"intimacy"  : @"curIntimacy",
        @"callIntimacy" : @"intimacyThreshold",
        @"isAudioIntimacyFree" : @"voiceFree",
        @"isVideoIntimacyFree" : @"videoFree",
        @"isGuardEachOther" : @"isTogetherGuard",
        @"voiceSignSwitch" : @"voiceSign",
        @"isVoiceSign" : @"currentVoiceSign",
        @"realAuthSwitch" : @"realAuth",
        @"isRealAuth" : @"currentRealAuth",
        @"isLocalBlock" : @"blockedTarget",
        @"isRemoteBlock" : @"blockedMe",
        @"isRemoteBanned" : @"targetBaned",
        @"isRemoteOnline" : @"online",
    };
}

/// 音视频弹窗的视频标题
- (id)videoAlertTitle {
    GCUserModel *user = MWCache.user;
    // 自己是陪聊用户，展示邀请通话
    if (user.ut == GCUserTypeMember) {
        NSString *income = (self.isGuardEachOther || !self.videoIncome.length) ? @"0" : self.videoIncome;
        return [NSString stringWithFormat:@"邀请视频通话（预估收益%@积分/分钟）", income];
    }
    // 免打扰
    if (self.videoMute) return @"视频聊天（免打扰）";
    // 亲密度未达到要求，则展示锁住的状态
//    if (self.intimacy < self.callIntimacy) {
//        UIImage *image = [GCIMModuleService imageNamed:@"im_chat_rtc_lock"];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = image;
//        attachment.bounds = CGRectMake(0, -4, 22, 22);
//        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
//        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@" 视频聊天"]];
//        return attributeString;
//    }
    // 非相互守护 && 亲密度未达到免费 && 非免费，展示金额
    if (/**!self.isGuardEachOther &&**/ !self.isVideoIntimacyFree && self.videoCoin > 0) {
        
        if([MWCache.user isFemale]){
            return [NSString stringWithFormat:@"视频聊天（对方消耗%lld金币/分钟）", self.videoCoin/100];
        }else{
            return [NSString stringWithFormat:@"视频聊天（%lld金币/分钟）", self.videoCoin/100];
        }
        
        
    } else {
        return @"视频聊天（免费）";
    }
}

/// 视频通话埋点的按钮名称
- (NSString *)videoTrackBtnName {
//    if (!self.videoMute && self.intimacy < self.callIntimacy) {
//        return @"视频被锁";
//    }
    return @"视频通话";
}

/// 音视频弹窗的音频标题
- (id)audioAlertTitle {
    GCUserModel *user = MWCache.user;
    // 自己是陪聊用户，展示邀请通话
    if (user.ut == GCUserTypeMember) {
        NSString *income = (self.isGuardEachOther || !self.audioIncome.length) ? @"0" : self.audioIncome;
        return [NSString stringWithFormat:@"邀请语音通话（预估收益%@积分/分钟）", income];
    }
    // 免打扰
    if (self.audioMute) return @"语音聊天（免打扰）";
    // 亲密度未达到要求，则展示锁住的状态
//    if (self.intimacy < self.callIntimacy) {
//        UIImage *image = [GCIMModuleService imageNamed:@"im_chat_rtc_lock"];
//        NSTextAttachment *attachment = NSTextAttachment.new;
//        attachment.image = image;
//        attachment.bounds = CGRectMake(0, -4, 22, 22);
//        NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
//        [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@" 语音聊天"]];
//        return attributeString;
//    }
    // 非互相守护 && 亲密度未达到免费 && 非免费，展示金额
    if (/**!self.isGuardEachOther &&**/ !self.isAudioIntimacyFree && self.audioCoin > 0) {
        if([MWCache.user isFemale]){
            return [NSString stringWithFormat:@"语音聊天（对方消耗%lld金币/分钟）", self.audioCoin/100];
        }else{
            return [NSString stringWithFormat:@"语音聊天（%lld金币/分钟）", self.audioCoin/100];
        }
        
    } else {
        return @"语音聊天（免费）";
    }
}

/// 语音通话埋点的按钮名称
- (NSString *)audioTrackBtnName {
//    if (!self.audioMute && self.intimacy < self.callIntimacy) {
//        return @"音频被锁";
//    }
    return @"音频通话";
}


@end
