//
//  GCUserAppealModel.m
//  GCReport
//
//  Created by xqh on 2022/3/7.
//

#import "GCUserAppealModel.h"

@implementation GCUserAppealModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"banInfo" : [GCBanInfo class],
             @"appealInfo" : [GCAppealInfo class],
    };
}


@end


@implementation GCFamilyAppealModel


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"freezeInfo" : [GCFreezeInfo class],
             @"appealInfo" : [GCAppealInfo class],
    };
};
@end


@implementation GCBanInfo


+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"banId" : @"id",};
}

/// 封禁时长描述
- (NSString *)displayBanDuration {
    if (self.isForeverBan) return @"永久封禁";
    int64_t duration = self.banEndTime - self.banTime;
    if (duration <= 0) return @"封禁";
    return [NSString stringWithFormat:@"封禁至%@", [NSDate stringYMDHMSFromTimeInterval:self.banEndTime]];
}


@end


@implementation GCFreezeInfo


@end

@implementation GCAppealInfo

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"appealId" : @"id",};
}


@end
