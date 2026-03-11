//
//  GCGlobalService.h
//  GCPublic
//
//  Created by alfie on 2022/7/10.
//
//  全局逻辑的服务类

#import <Foundation/Foundation.h>
//#import "GCRecommendVideoModel.h"

@interface GCGlobalService : NSObject
// 推荐视频间隔时间 登录自动触发一次，后续按照15s、40s、120s、循环120s，切换页面时触发一次
@property (nonatomic ,assign)NSInteger recommendVideoSpace;


/// 检查设备指纹是否一致
- (void)authDeviceToken;

/// 更新金币消息的过期状态
- (void)updatePointExpiredStatus:(int64_t)conversationId;


// 新版本视频推荐
- (void)alertFateVideoRecommendIfNeeded;




@end



