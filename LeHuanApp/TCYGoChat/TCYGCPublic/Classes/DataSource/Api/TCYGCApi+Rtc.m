//
//  GCApi+Rtc.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCApi+Rtc.h"

@implementation TCYGCApi (Rtc)

#pragma mark - 音视频通话
/// 创建声网房间
//- (void)createAgoraRoom:(int64_t)remoteUserId callType:(GCCallType)callType {
//    NSDictionary *param = @{
//        @"type" : @(callType),
//        @"targetId" : @(remoteUserId),
//    };
//    [[[self makeParameters:param] makeReqOp:(GCReqOp_AgoraToken)] SOCKET];
//}


/// 创建声网房间
- (void)createAgoraRoom:(int64_t)remoteUserId
               callType:(GCCallType)callType
              sourceType:(NSInteger)sourceType
{
    NSDictionary *param = @{
        @"type" : @(callType),
        @"targetId" : @(remoteUserId),
        @"sourceType" : @(sourceType),
       // @"videoRecommend" : @(videoRecommend),
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AgoraToken)] SOCKET];
}

/// 获取通话信息(对方收费，是否免打扰)
- (void)getRtcInfo:(int64_t)remoteUserId;{
    [[[self makeParameters:@{@"targetId" : @(remoteUserId)}] makeReqOp:(GCReqOp_RtcInfo)] SOCKET];
}

/// 开始通话，用于服务端开始计费，请求成功会返回一个唯一标识RtcId
- (void)startRtc:(int64_t)remoteUserId callType:(GCCallType)callType roomId:(NSString *)roomId {
    NSDictionary *param = @{ 
        @"type" : @(callType),
        @"targetId" : @(remoteUserId),
        @"AgoraChannel" : roomId ?: @"",
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_RtcStart)] SOCKET];
}

/// 结束通话，用于服务端结束计费
- (void)endRtc:(int64_t)rtcId {
    [[[self makeParameters:@{@"id" : @(rtcId)}] makeReqOp:(GCReqOp_RtcEnd)] SOCKET];
}

/// 结束通话，用于服务端结束计费
- (void)pingRtc:(int64_t)rtcId {
    [[[self makeParameters:@{@"id" : @(rtcId)}] makeReqOp:(GCReqOp_RtcPing)] SOCKET];
}

- (void)getRtcCountDownInfo:(int64_t)targetId callType:(GCCallType)callType
{
    NSDictionary *parames = @{@"targetId":@(targetId),@"callType":@(callType)};
    [[[self makeParameters:parames] makeReqOp:(GCReqOp_RtcCountDown)] SOCKET];
}


#pragma mark - 语音速配
/// 获取速配信息
- (void)getMatchInfo:(GCCallType)callType {
    [[[self makeParameters:@{@"matchType" : callType == GCCallTypeVideoMatch ? @(2) : @(1)}] makeReqOp:(GCReqOp_MatchInfo)] SOCKET];
}

/// 开始速配
//- (void)startMatch:(GCCallType)callType {
//    [[[self makeParameters:@{@"matchType" : callType == GCCallTypeVideoMatch ? @(2) : @(1)}] makeReqOp:(GCReqOp_StartAudioMatch)] SOCKET];
//}

- (void)startMatch:(GCCallType)callType {
    [[[self makeParameters:@{@"kind" : callType == GCCallTypeVideoMatch ? @(2) : @(1)}] makeReqOp:(GCReqOp_StartAudioMatch)] SOCKET];
}

/// 停止速配
//- (void)endMatch {
//    [[self makeReqOp:(GCReqOp_EndMatch)] SOCKET];
//}

- (void)endMatchWithChannel:(NSString *)channel
{
    NSDictionary *param = @{
        @"channel" : channel ?:@"",
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_EndMatch)] SOCKET];
}

/// 获取音视频速配弹幕
- (void)getRtcMatchBulletScreen:(GCCallType)callType {
    [[[self makeParameters:@{@"matchType" : callType == GCCallTypeVideoMatch ? @(2) : @(1)}] makeReqOp:(GCReqOp_RtcMatchBulletScreen)] SOCKET];
}



- (void)requestRtcPointAndIntimacy:(NSString *)roomId
{
    NSDictionary *param = @{
        @"roomId" : roomId ?:@"",
    };
    
    [[[self makeParameters:param] makeReqOp:(GCReqOp_EndRtcPointIntimacy)] SOCKET];
}


- (void)acceptMatch:(NSString *)channel
{
    NSDictionary *param = @{
        @"channel" : channel ?:@"",
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_AccpetMatch)] SOCKET];
}




- (void)rejectMatch:(NSString *)channel
{
    NSDictionary *param = @{
        @"channel" : channel ?:@"",
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_RejectMatch)] SOCKET];
}


/// 男用户获取视频速配推荐用户列表
- (void)requestVideoMatchList
{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_VideoMatchList)] SOCKET];
}

// 获取间隔时间
- (void)requestVideoMatchIntervalTime
{
    [[[self makeParameters:nil] makeReqOp:(GCReqOp_VideoMatchIntervalTime)] SOCKET];
}

- (void)requestRoomCallTime:(NSArray *)room
{
    NSDictionary *param = @{
        @"room" : room,
    };
    [[[self makeParameters:param] makeReqOp:(GCReqOp_CallDuration)] SOCKET];
}

@end
