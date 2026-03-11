//
//  GCRtcClient.h
//  GCRtc
//
//  Created by alfie on 2022/1/29.
//
//  音视频逻辑处理类

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCRtcInfo.h>

@interface GCRtcClient : NSObject

@property (nonatomic ,assign)int64_t latestResponseMsgId;

@property (nonatomic ,assign)GCCallType showType;

/// 单例
+ (instancetype)defaultClient;

/// 是否处于音视频通话中
- (BOOL)hasCall;

/// 获取正在通话的对象Id，如果没有在通话，返回0
- (int64_t)remoteId;

/// 获取正在通话的类型，如果没有在通话，返回GCCallTypeNone
- (GCCallType)callType;

/// 获取通话状态
- (GCCallStatus)callStatus;

/// 获取当前通话控制器是否为全屏状态，如果为浮窗或者没有在通话，则返回false
- (BOOL)isCallVcFullScreen;

/// 如果正在通话且控制器处于全屏状态，将控制器收起到浮窗
- (void)animateCallVcToFloatView;

/*!
 *  @brief 发起单聊音视频通话
 *
 *  @param callType     通话类型，音频或视频
 *  @param remoteUserId 被呼叫的远程用户Id
 *  @param entrance     入口
 */
- (void)startCallWithType:(GCCallType)callType remoteUserId:(int64_t)remoteUserId entrance:(GCRtcEntrance)entrance rtcInfo:(GCRtcInfo *)rtcInfo completion:(MWResponseBlock)completion;

/// 结束当前通话
- (void)endCall;


- (void)requestEndPointAndiIntimacy:(void(^)(void))completion;



@end
