//
//  GCMatchMakingMicModel.m
//  GCRoom
//
//  Created by alfie on 2022/6/28.
//

#import "QX9_GCMatchMakingMicModel_MY7.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "QX9_GCMatchMakingLevelModel_MY7.h"

@implementation QX9_GCMatchMakingMicModel_MY7

/// 心动值：根据当前配对成功的两个人在本次相亲活动内的热度值再乘10（因为热度值需要/100，所以最终结果是/10）
- (int64_t)heartValue {
    return (self.leftMic.member.hot + self.rightMic.member.hot) / 10;
}

/// 心动值的展示
- (NSString *)displayHeartValue {
    int64_t heartValue = self.heartValue;
    if (heartValue < 10000) {
        return [NSString stringWithFormat:@"%lld", heartValue];
    }
    // 保留一位小数
    return [NSString stringWithFormat:@"%.1fw", heartValue/10000.0];
}

/// 心动约会时，展示的气泡提示
- (NSString *)displayBubbleHeart {
    int64_t heartValue = self.heartValue;
    GCMatchMakingLevelInfoModel *info;
    QX9_GCMatchMakingLevelModel_MY7 *model = MWCache.matchMakingLevel;
    // 遍历档位数组，找到当前value所在的档位
    for (int i = 0; i < model.items.count; i++) {
        info = model.items[i];
        if (heartValue < info.value) break;
    }
    // 已达成最高级
    if (info == model.items.lastObject && heartValue >= info.value) {
        return [NSString stringWithFormat:@"已达成%@", info.name];
    }
    int64_t distance = info.value - heartValue;
    NSString *displayDistance = distance < 10000 ? [NSString stringWithFormat:@"%lld", distance] : [NSString stringWithFormat:@"%.1fw", distance/10000.0];;
    return [NSString stringWithFormat:@"还差%@心动值将达成%@", displayDistance, info.name];
}

/// 游戏结束时，公屏上展示的消息提示语
- (NSString *)displayEndMsg {
    if (!self.levelInfo) return nil;
    return [NSString stringWithFormat:@"恭喜 %@ 与 %@ 达成%@", self.leftMic.member.user.nickname, self.rightMic.member.user.nickname, self.levelInfo.name];
}

/// 根据当前心动值，返回对应的levelInfo，前提是保证接口已拉取
- (GCMatchMakingLevelInfoModel *)levelInfo {
    int64_t heartValue = self.heartValue;
    GCMatchMakingLevelInfoModel *result;
    QX9_GCMatchMakingLevelModel_MY7 *model = MWCache.matchMakingLevel;
    // 遍历档位数组，找到当前value所在的档位
    for (int i = 0; i < model.items.count; i++) {
        GCMatchMakingLevelInfoModel *info = model.items[i];
        if (heartValue < info.value) break;
        result = info;
    }
    return result;
}



@end
