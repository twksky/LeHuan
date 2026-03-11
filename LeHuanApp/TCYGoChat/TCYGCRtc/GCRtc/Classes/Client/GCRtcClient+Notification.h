//
//  GCRtcClient+Notification.h
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//
//  监听系统通知、异地登录通知的处理

#import "GCRtcClient.h"

@interface GCRtcClient (Notification)

/// 添加通知
- (void)addNotifications;

/// 传感器监听开关
- (void)enableProximityMonitoring:(BOOL)enable;


- (void)closeRtcrtcIllegallyAlertView;

@end





