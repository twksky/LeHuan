//
//  GCMatchMakingMicModel.h
//  GCRoom
//
//  Created by alfie on 2022/6/28.
//
//  相亲房用于展示的麦位模型

#import <Foundation/Foundation.h>
#import "GCRoomMicModel.h"
#import "QX9_GCMatchMakingLevelModel_MY7.h"

@interface QX9_GCMatchMakingMicModel_MY7 : NSObject

/** 左麦位 */
@property (nonatomic, strong) GCRoomMicModel            *leftMic;

/** 右麦位 */
@property (nonatomic, strong) GCRoomMicModel            *rightMic;

/** 记录心动值在自己前面的那一对，只有心动约会环节有 */
@property (nonatomic, weak) QX9_GCMatchMakingMicModel_MY7       *pre;

/** 记录心动值在自己后面的那一对，只有心动约会环节有 */
@property (nonatomic, weak) QX9_GCMatchMakingMicModel_MY7       *next;

/** 记录已经播放过心动值升级动效的等级 */
@property (nonatomic, assign) int64_t                   lastLevel;

/// 心动值：根据当前配对成功的两个人在本次相亲活动内的热度值再乘10
- (int64_t)heartValue;

/// 心动值的展示：1.2W
- (NSString *)displayHeartValue;

/// 心动约会时，展示的气泡提示
- (NSString *)displayBubbleHeart;

/// 游戏结束时，公屏上展示的消息提示语
- (NSString *)displayEndMsg;

/// 根据当前心动值，返回对应的levelInfo，前提是保证接口已拉取
- (GCMatchMakingLevelInfoModel *)levelInfo;


@end


