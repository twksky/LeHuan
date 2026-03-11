//
//  GCChatActivityModel.m
//  GCIM
//
//  Created by HuanZheng on 2022/3/30.
//

#import "QX9_GCChatActivityModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCChatActivityModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([QX9_GCChatActivityModel_MY7 new], aId): @"id",
    };
}

@end

@implementation GCChatActivityListModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCChatActivityListModel new], items): QX9_GCChatActivityModel_MY7.class,
    };
}

/// 获取某个jumpType类型的活动表
- (NSArray *)getActivityListWithJumpType:(GCActivityJumpType)jumpType {
    NSMutableArray *array = [NSMutableArray array];
    [self.items enumerateObjectsUsingBlock:^(QX9_GCChatActivityModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.jumpType == jumpType) {
            [array addObject:obj];
        }
    }];
    return [array copy];
}

@end

@implementation GCChatFamilyPrestigeModel

@end


