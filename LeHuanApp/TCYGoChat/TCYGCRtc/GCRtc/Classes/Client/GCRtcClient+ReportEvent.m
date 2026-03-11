//
//  GCRtcClient+Alerter.m
//  GCRtc
//
//  Created by alfie on 2022/7/7.
//

#import "GCRtcClient+ReportEvent.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCRtcClient+Extension.h"
@implementation GCRtcClient (ReportEvent)


#pragma mark - 收到服务端推送的异常通知

- (void)reportSeverExceptEvent
{
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    
    GCCallType callType = vm.callType;
    
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    
    int64_t remoteUserId = vm.remote.user.userId;
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_System_Auto_End_Video_Chat targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_System_Auto_End_Video_Match targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_System_Auto_End_Video_Recommend targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_System_Auto_End_Video_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_System_Auto_End_Video_Home targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_System_Auto_End_Video_Other targetId:remoteUserId];
        }
            break;
    }
}


#pragma mark - 对方拒绝埋点

- (void)reportRemoteRejectEvent
{
    
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    GCCallType callType = vm.callType;
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    
    int64_t remoteUserId = vm.remote.user.userId;
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_User_Reject_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_User_Reject_Video_Match targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_User_Reject_Video_Recommend targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_User_Reject_Video_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_User_Reject_Video_Home targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_User_Reject_Video_Other targetId:remoteUserId];
        }
            break;
    }
}



// 自己取消
- (void)reportCancelEvent
{
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    GCCallType callType = vm.callType;
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    
    int64_t remoteUserId = vm.remote.user.userId;
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Chat targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Video_Match targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Video_Recommend targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Video_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Video_Home targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Video_Other targetId:remoteUserId];
        }
            break;
    }
}



// 用户通话时长
- (void)reportVideoTimeEvent
{
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    GCCallType callType = vm.callType;
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    int64_t remoteUserId = vm.remote.user.userId;
    
    int64_t callTime = (int64_t)(self.vm.callTime/1000);
    NSString *videoCallTimeType = nil;
    NSString *videoCallTimeDesc = nil;
    if(callTime < 60){
        videoCallTimeType = @"short_one_minute";
        videoCallTimeDesc = @"小于1分钟";
    }else if(callTime < 2*60){
       
        videoCallTimeType = @"one_minute_two_minute";
        videoCallTimeDesc = @"1-2分钟";
    }else if (callTime < 3*60){
        videoCallTimeType = @"one_minute_two_minute";
        videoCallTimeDesc = @"2-3分钟";
       
    }else if(callTime < 5*60){
        videoCallTimeType = @"three_minute_five_minute";
        videoCallTimeDesc = @"3-5分钟";
       
      
    }else if(callTime < 10*60){
        
        videoCallTimeType = @"five_minute_ten_minute";
        videoCallTimeDesc = @"5-10分钟";
    }else{
        videoCallTimeType = @"over_ten_minute";
        videoCallTimeDesc = @"10分钟以上";
    }
    
    NSDictionary *ext = @{@"videoCallTimeType":videoCallTimeType,@"videoCallTimeDesc":videoCallTimeDesc,@"time":@(callTime)};
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            //[QX9_GCDataUtils_MY7 reportEvent:UEvent_Self_Cancel_Chat targetId:remoteUserId];
            
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Time_Video_Chat rtcExt:ext targetId:remoteUserId];
            
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Time_Video_Match rtcExt:ext targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Time_Video_Recommend rtcExt:ext targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Time_Video_Show rtcExt:ext targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Time_Video_Home rtcExt:ext targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Time_Video_Other rtcExt:ext targetId:remoteUserId];

        }
            break;
    }
}


// 超时未接听
- (void)reportNoResponseEvent
{
    if(!self.vm.local.isCaller) return;
    
    
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    GCCallType callType = vm.callType;
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    
    int64_t remoteUserId = vm.remote.user.userId;
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_TimeOut_Video_Chat targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_TimeOut_Video_Match targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_TimeOut_Video_Recommend targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_TimeOut_Video_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_TimeOut_Video_Home targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_TimeOut_Video_Other targetId:remoteUserId];
        }
            break;
    }
    
}



// 成功接听
- (void)reportAcceptSuccessEvent
{
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    GCCallType callType = vm.callType;
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    
    int64_t remoteUserId = vm.remote.user.userId;
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Connected_Success_Chat targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Connected_Success_Video_Match targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Connected_Success_Video_Recommend targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Connected_Success_Video_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Connected_Success_Video_Home targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Connected_Success_Video_Other targetId:remoteUserId];
        }
            break;
    }
}


// 主动挂断
- (void)reportHangUpActiveEvent{
    QX9_GCRtcViewModel_MY7 *vm = self.vm;
    GCCallType callType = vm.callType;
    if(callType == GCCallTypeNone ||
       callType == GCCallTypeAudio ||
       callType == GCCallTypeAudioMatch ||
       callType == GCCallTypeAudioEnergy){
        
        return;
    }
    
    GCRtcEntrance entrance = vm.entrance;
    
    int64_t remoteUserId = vm.remote.user.userId;
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
      
        case GCRtcEntranceTips:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Hangup_Video_Chat targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoMatch:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Hangup_Video_Match targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoRecommend:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Hangup_Video_Recommend targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceVideoListShow:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Hangup_Video_Show targetId:remoteUserId];
        }
            break;
            
        case GCRtcEntranceAppMainHome:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Hangup_Video_Home targetId:remoteUserId];
        }
            break;
            
        default:
        {
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_Hangup_Video_Other targetId:remoteUserId];
        }
            break;
    }
}



@end
