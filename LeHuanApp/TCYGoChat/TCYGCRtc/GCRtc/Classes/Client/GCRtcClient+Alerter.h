//
//  GCRtcClient+Alerter.h
//  GCRtc
//
//  Created by alfie on 2022/7/7.
//
//  弹窗逻辑

#import "GCRtcClient.h"

@interface GCRtcClient (Alerter)

/// 弹出违规弹窗
- (void)alertIllegally;

/// 弹出对方不在线弹窗
- (void)alertRemoteOffline:(int64_t)remoteUserId;

/// 弹出对方忙线弹窗
- (void)alertRemoteBusy:(int64_t)remoteUserId;

/// 余额不足弹窗
- (void)alertBalanceNotEnoughWithFrontPage:(NSString *_Nullable)frontPage isFake:(BOOL)isFake entrance:(GCRtcEntrance)entrance;

// 这个弹框主要针对视屏聊天界面，余额不足
- (void)fake_alertBalanceNotEnoughWithFrontPage:(NSString *_Nullable)frontPage isFake:(BOOL)isFake completion:(void(^_Nullable)(BOOL isSuccess, NSString *_Nullable error))completion;

@end



