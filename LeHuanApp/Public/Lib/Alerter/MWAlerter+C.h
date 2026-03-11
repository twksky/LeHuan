//
//  MWAlerter+C.h
//  GCPublic
//
//  Created by apple on 2022/1/22.
//
//  MWAlerter扩展

#import <MWAlerter/MWAlerter.h>

@interface MWAlerter (C)

/// 在线公告弹窗
+ (instancetype _Nullable)alertOnlineSystemViewWithTitle:(nullable NSString *)title
                                           msg:(nullable NSString *)msg
                                      duration:(int32_t)duration;

@end



