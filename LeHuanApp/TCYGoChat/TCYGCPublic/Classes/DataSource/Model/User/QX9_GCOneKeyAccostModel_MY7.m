//
//  QX9_GCOneKeyAccostModel_MY7.m
//  GCPublic
//
//  Created by Apple on 2023/7/12.
//

#import "QX9_GCOneKeyAccostModel_MY7.h"

@implementation QX9_GCOneKeyAccostModel_MY7


+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"user" :[QX9_GCOneKeyAccostUserModel_MY7 class],
    };
}

@end


@implementation QX9_GCOneKeyAccostUserModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"userId" : @"userID",
    };
}

- (instancetype)init
{
    self = [super init];
    if(self){
        _checked = YES;
    }
    return self;
}

@end

@implementation QX9_GCOneKeyCountDown_MY7

/// 通话时长展示
- (NSString *)displayTime:(NSInteger)leftTime {
    if (leftTime <= 0) return @"";
    int minute = (int)(leftTime/60);
    int second = (int)((leftTime)%60);
    return [NSString stringWithFormat:@"%02d:%02d", minute, second];
}

@end
