//
//  GCRtcViewModel.m
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//

#import "QX9_GCRtcViewModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDatabase.h>

@implementation QX9_GCRtcViewModel_MY7

#pragma mark - 构造
/// 构造单聊音视频通话方法
+ (instancetype)modelWithCallType:(GCCallType)callType isCaller:(BOOL)isCaller remoteUserId:(int64_t)remoteUserId entrance:(GCRtcEntrance)entrance rtcInfo:(GCRtcInfo *)rtcInfo {
    
    QX9_GCRtcViewModel_MY7 *vm = QX9_GCRtcViewModel_MY7.new;
    vm.rtcInfo = rtcInfo;
    vm.callType = callType;
    GCUserModel *remoteUser = [GCDatabase getUserWithId:remoteUserId];
    if (!remoteUser) {
        remoteUser = GCUserModel.new;
        remoteUser.userId = remoteUserId;
        [GCApi.new getUserInfoDetailWithUserId:remoteUserId access:NO];
    }
    vm.remote.user = remoteUser;
    isCaller ? (vm.local.isCaller = YES) : (vm.remote.isCaller = YES);
    vm.entrance = entrance;
    vm.status = isCaller ? GCCallStatusDialing : GCCallStatusInviting;
    return vm;
}

/// 构造单聊音视频通话方法，发起方
+ (instancetype)callerModelWithCallType:(GCCallType)callType remoteUserId:(int64_t)remoteUserId entrance:(GCRtcEntrance)entrance rtcInfo:(GCRtcInfo *)rtcInfo {
    return [QX9_GCRtcViewModel_MY7 modelWithCallType:callType isCaller:YES remoteUserId:remoteUserId entrance:entrance rtcInfo:(GCRtcInfo *)rtcInfo];
}

/// 构造单聊音视频通话方法，接收方
+ (instancetype)calleeModelWithReceivedMsg:(GCMessage *)msg {
    GCRtcMessageContent *content = msg.content;
    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 modelWithCallType:content.callType isCaller:NO remoteUserId:msg.fromId entrance:(GCRtcEntranceUnknown) rtcInfo:nil];
    vm.channel = QX9_GCRtcChannelModel_MY7.new;
    vm.channel.roomId = content.roomId;
    vm.channel.token = content.token;
    vm.entrance = content.entrance;
    return vm;
}



+ (instancetype)makeFakeChatVmWithMsg:(GCMessage *)msg
{
    GCMatchMessageContent *content = msg.content;
    GCCallType callType = GCCallTypeVideo;
    
    if(content.kind == 1){
        callType = GCCallTypeAudio;
    }else{
        callType = GCCallTypeVideo;
    }
    
    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 modelWithCallType:callType isCaller:NO remoteUserId:msg.conversationId entrance:(GCRtcEntranceVideoMatch) rtcInfo:nil];
    vm.matchChannel = content.channel;
    vm.entrance = GCRtcEntranceVideoMatch;
    vm.nativeEntrance = GCAppNativeRtcEntranceMatchFakeCall;
    vm.status = GCCallStatusInviting;
    return vm;
}







/// 构造单聊音视频通话方法，速配通话
+ (instancetype)matchModelWithCallType:(GCCallType)callType {
    QX9_GCRtcViewModel_MY7 *vm = QX9_GCRtcViewModel_MY7.new;
    vm.callType = callType;
    vm.entrance = callType == GCCallTypeAudioMatch ? GCRtcEntranceAudioMatch : GCRtcEntranceVideoMatch;
    vm.matchStatus = GCRtcMatchStatusMatching;
    return vm;
}

/// 构造单聊音视频通话方法，音视频速配
- (void)matchWithReceivedMsg:(GCMessage *)msg {
    GCSystemMessageContent *content = msg.content;
    self.channel = QX9_GCRtcChannelModel_MY7.new;
    self.channel.roomId = content.payload[@"channel_name"];
    self.channel.token = content.payload[@"token"];
    GCUserModel *remoteUser = msg.sender;
    self.remote.user = remoteUser;
    self.callType = (msg.msgType == GCMessageType_AudioMatch) ? GCCallTypeAudioMatch : GCCallTypeVideoMatch;
    self.local.isCaller = self.local.user.gender == GCGenderTypeMale;
    self.matchStatus = GCRtcMatchStatusSuccess;
    self.status = GCCallStatusConnecting;
}


#pragma mark - Getter
// 自己
- (QX9_GCRtcMember_MY7 *)local {
    if (!_local) {
        _local = QX9_GCRtcMember_MY7.new;
        _local.user = MWCache.user;
        
    }
    return _local;
}

// 对方
- (QX9_GCRtcMember_MY7 *)remote {
    if (!_remote) {
        _remote = QX9_GCRtcMember_MY7.new;
    }
    return _remote;
}

/// 获取通话发起方Id
- (int64_t)callerId {
    return self.local.isCaller ? self.local.user.userId : self.remote.user.userId;
}

/// 是否语音类型的通话（语音通话 || 语音速配）
- (BOOL)isAudio {
    return self.callType == GCCallTypeAudio || self.callType == GCCallTypeAudioMatch || self.callType == GCCallTypeAudioEnergy;
}

/// 是否速配类型的通话（语音速配 || 视频速配）
- (BOOL)isMatch {
    return self.callType == GCCallTypeAudioMatch || self.callType == GCCallTypeVideoMatch;
}

/// 是否语音类型的通话（语音通话 || 语音能量通话 || 语音速配）
+ (BOOL)isAudioCallType:(GCCallType)callType {
    return callType == GCCallTypeAudio || callType == GCCallTypeAudioMatch || callType == GCCallTypeAudioEnergy;
}

/// 是否能量拨打类型
- (BOOL)isEnergy {
    return self.callType == GCCallTypeAudioEnergy || self.callType == GCCallTypeVideoEnergy;
}

/// 是否推荐类型
- (BOOL)isRecommend {
    return self.callType == GCCallTypeVideoRecommend;
}

/// 是否推荐类型的通话（推荐视频通话）
+ (BOOL)isRecommendCallType:(GCCallType)callType {
    return callType == GCCallTypeVideoRecommend;
}

/// 是否聊天页面的入口
+ (BOOL)isChatEntrance:(GCRtcEntrance)entrance {
    return entrance == GCRtcEntranceChatBar || entrance == GCRtcEntranceCell || entrance == GCRtcEntranceEnergy || entrance == GCRtcEntranceInvitation;
}

/// 通话时长展示
- (NSString *)displayCallTime {
    if (self.callTime <= 1000) return @"00:00";
    int minute = (int)(self.callTime/60000);
    int second = (int)((self.callTime/1000)%60);
    return [NSString stringWithFormat:@"%02d:%02d", minute, second];
}


- (NSString *)displayLeftTime
{
    int64_t costCoin = self.isAudio ? self.countdownInfo.voiceCoin : self.countdownInfo.videoCoin;
    // 通话免费不显示
    if(costCoin <=0){
        return @"";
    }
    
    int countMinute = 60;
    
    if(self.leftTime > countMinute*1000 ){
        return @"";
    }
    
    if(self.leftTime <= countMinute*1000 && self.leftTime >0){
        int minute = (int)(self.leftTime/60000);
        int second = (int)((self.leftTime/1000)%60);
        return  [NSString stringWithFormat:@"%02d:%02d", minute, second];
    }
   
    return @"";
   
}

// 倒计时显示
//- (NSString *)disPlayCountDownTime
//{
//    NSInteger leftTime = 60*1000;
//
//    if(self.)
//}

/// 推荐通话金额展示
//- (NSString *)displayRecommendCallPrice {
//    // 非推荐通话 || 自己不是发起方，则不用展示金额
//    if (!self.isRecommend || !self.local.isCaller) return nil;
//    // 费用从第10秒开始，只展示5秒钟，超过15秒，则不展示
//    if (self.callTime >= 15000) return nil;
//    // 前9秒，展示0元
//    if (self.callTime < 10000) return @"通话费用0金币/前10秒";
//    // 第10秒，显示具体费用
//    return [NSString stringWithFormat:@"通话费用%lld金币/分钟", self.rtcInfo.videoRecommendCoin/100];
//}

/// 推荐通话金额展示
- (NSString *)displayRecommendCallPrice {
    
//    if(self.status !=GCCallStatusDialing &&
//       self.status !=GCCallStatusInviting &&
//       !self.isAudio){
//        return @"";
//    }
    
    // 每分钟消费金币
    //int64_t costCoin = self.isAudio ? self.rtcInfo.audioCoin : self.rtcInfo.videoCoin;
    
    if (self.isAudio && self.rtcInfo.isAudioIntimacyFree) {
        return @"通话费用免费";
    }
    
    if (!self.isAudio && self.rtcInfo.isVideoIntimacyFree) {
        return @"通话费用免费";
    }
    
    int64_t costCoin = 0;
    if (self.countdownInfo) {
        costCoin = self.isAudio ? self.countdownInfo.voiceCoin : self.countdownInfo.videoCoin;
    }else{
        costCoin = self.isAudio ? self.rtcInfo.audioCoin : self.rtcInfo.videoCoin;
    }
    
    
    
    if(costCoin <= 0){
        return @"通话费用免费";
    }
    
    NSString *priceDes = nil;
    
    if([self.local.user isFemale]){
        priceDes = [NSString stringWithFormat:@"收益%lld金币/分钟",costCoin/100];
        
    }else{
        priceDes = [NSString stringWithFormat:@"%lld金币/分钟",costCoin/100];
    }
    
    return priceDes;
    
}




/// 通话类型描述
- (NSString *)displayCallType {
    switch (self.callType) {
        case GCCallTypeAudio: return @"语音通话";
        case GCCallTypeAudioEnergy: return @"语音能量通话";
        case GCCallTypeAudioMatch: return @"语音匹配";
        case GCCallTypeVideo: return @"视频通话";
        case GCCallTypeVideoEnergy: return @"视频能量通话";
        case GCCallTypeVideoMatch: return @"视频匹配";
        case GCCallTypeVideoRecommend: return @"视频通话";
        default: return @"";
    }
}

/// 提示语
- (NSString *)displayLocalEndReason {
//    if (event == GCCallEndReasonException) {
//        if (self.vm.status == GCCallStatusCalling) {
//            reason = GCCallEndReasonLocalHangup;
//        } else {
//            reason = self.vm.local.isCaller ? GCCallEndReasonCancel :  GCCallEndReasonReject;
//        }
//    }
    
//            if (self.vm.endReason == MWCallEndReasonHasNoNet) eventType = MORtcEventFailed;
//            if (self.vm.endReason == MWCallEndReasonJoinRoomFailed) eventType = MORtcEventFailed;
//            if (self.vm.endReason == MWCallEndReasonLocalHangup) eventType = MORtcEventHangup;
//            if (self.vm.endReason == MWCallEndReasonDeviceCallIncome) {
//                if (self.vm.connectSuccess) {
//                    eventType = MORtcEventHangup;
//                } else {
//                    eventType = self.vm.direction == MWCallDirectionCaller ? MORtcEventCancel : MORtcEventReject;
//                }
//            }
    switch (self.local.endReason) {
            
        case GCRtcEventNoResponse:
            return self.local.isCaller ? @"对方无应答" : @"对方已挂断，通话结束";

        case GCRtcEventHangup:
            return self.local.isEndder ? @"通话结束" : @"对方已挂断，通话结束";

        case GCRtcEventCancel:
            return self.local.isCaller ? @"通话已取消" : @"对方已挂断，通话结束";

        case GCRtcEventReject:
            return self.local.isCaller ? (self.callType == GCCallTypeAudio ? @"对方拒绝了你的语音通话请求" : @"对方拒绝了你的视频通话请求") : @"已拒绝，通话结束";
            
        case GCRtcEventBusy:
            return @"忙线中";

        default:
            return @"通话结束";
    }
    return @"";
}


#pragma mark - Setter
- (void)setMatchStatus:(GCRtcMatchStatus)matchStatus {
    if (_matchStatus != matchStatus) {
        _matchStatus = matchStatus;
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidChangeRtcMatchStatus object:@(matchStatus) userInfo:@{@"callType" : @(self.callType)}];
    }
}


- (NSString *)tipsDescription:(NSInteger)index
{
    
    switch (index) {
        case 0:
        {
            return @"严禁通过引流其他App、网站/添加外部联系方式/约线下见面等理由进行引流、广告等违规行为，系统检测将自动中断通话，频繁违规将进行封号处理！";
        }
            break;
            
        case 1:
        {
            return @"如发现对方有违规行为，如恶意挡屏/不露脸、涉黄低俗、金钱/色情交易、诈骗/广告/引流等，请联系App内在线客服举报！";
        }
            
            break;
            
        default:
            break;
    }
    return @"严禁通过引流其他App、网站/添加外部联系方式/约线下见面等理由进行引流、广告等违规行为，系统检测将自动中断通话，频繁违规将进行封号处理！";
}


- (NSMutableArray *)rtcIllegallyTipsArray
{
    if (!_rtcIllegallyTipsArray) {
        _rtcIllegallyTipsArray = [NSMutableArray array];
    }
    return _rtcIllegallyTipsArray;
}

@end
