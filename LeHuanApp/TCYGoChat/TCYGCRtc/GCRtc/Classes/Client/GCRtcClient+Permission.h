//
//  GCRtcClient+Permission.h
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//
//  处理音视频权限请求

#import "GCRtcClient.h"
#import "GCRtcClient+Extension.h"

@interface GCRtcClient (Permission)

/// 请求权限
- (void)requestPermissions:(GCRequestPermissionBlock)completion callType:(GCCallType)callType hideWhenTouchBtn:(BOOL)hideWhenTouchBtn;

@end

