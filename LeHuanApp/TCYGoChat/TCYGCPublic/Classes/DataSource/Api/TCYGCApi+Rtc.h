//
//  GCApi+Rtc.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  音视频模块接口

#import "TCYGCApi.h"

@interface TCYGCApi (Rtc)

/// 创建声网房间
//- (void)createAgoraRoom:(int64_t)remoteUserId callType:(GCCallType)callType;

/// 创建声网房间
- (void)createAgoraRoom:(int64_t)remoteUserId
               callType:(GCCallType)callType
             sourceType:(NSInteger)sourceType;

/// 获取通话信息(对方收费，是否免打扰)
- (void)getRtcInfo:(int64_t)remoteUserId;

/// 开始通话，用于服务端开始计费，请求成功会返回一个唯一标识RtcId
- (void)startRtc:(int64_t)remoteUserId callType:(GCCallType)callType roomId:(NSString *)roomId;

/// 结束通话，用于服务端结束计费
- (void)endRtc:(int64_t)rtcId;

/// 结束通话，用于服务端结束计费
- (void)pingRtc:(int64_t)rtcId;

/// 获取速配信息
- (void)getMatchInfo:(GCCallType)callType;

/// 开始速配
- (void)startMatch:(GCCallType)callType;

/// 停止速配
//- (void)endMatch;

/// 获取音视频速配弹幕
- (void)getRtcMatchBulletScreen:(GCCallType)callType;


- (void)getRtcCountDownInfo:(int64_t)targetId callType:(GCCallType)callType;


// 通话结束后获取亲密度和积分
- (void)requestRtcPointAndIntimacy:(NSString *)roomId;

- (void)endMatchWithChannel:(NSString *)channel;


- (void)acceptMatch:(NSString *)channel;

//- (void)cancelMatch:(NSString *)channel;


- (void)rejectMatch:(NSString *)channel;

/// 男用户获取视频速配推荐用户列表
- (void)requestVideoMatchList;


// 获取间隔时间
- (void)requestVideoMatchIntervalTime;

- (void)requestRoomCallTime:(NSArray *)room;

@end



