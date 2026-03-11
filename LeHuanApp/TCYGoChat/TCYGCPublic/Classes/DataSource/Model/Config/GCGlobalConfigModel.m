//
//  GCGlobalConfigModel.m
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//

#import "GCGlobalConfigModel.h"

@implementation GCGlobalConfigModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"videoRtcSwitch" : @"videoCall",
        @"incomeSwitch" : @"income",
        @"hideFamily" : @"hideFamilyAndChatSquare",
    };
}

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"familyCfg" : [GCGlobalConfigFamily class]};
}


@end


@implementation GCGlobalConfigFamily

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"fmt" : [GCGlobalConfigFamilyFMT class]};
}

@end

@implementation GCGlobalConfigIndexItem

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"itemId" : @"id",
    };
}

@end

@implementation GCGlobalConfigIndex

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items" : GCGlobalConfigIndexItem.class,
    };
}

@end





@implementation GCGlobalConfigFamilyFMT

@end

@interface GCGlobalConfigNoble ()
//贵族map
@property (nonatomic, strong) NSMutableDictionary *nobleListMap;
@end

@implementation GCGlobalConfigNoble
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"nobleList" : GCNobleModel.class,
        @"authorities": GCNobleAuthorityModel.class,
    };
}

/// 获取对应的贵族信息
/// @param nobleId 贵族id
- (GCNobleModel *)getNobleWtihId:(int64_t)nobleId {
    GCNobleModel *noble = [self.nobleListMap objectForKey:@(nobleId)];
    return noble;
}

- (NSMutableDictionary *)nobleListMap {
    if (!_nobleListMap) {
        _nobleListMap = [NSMutableDictionary dictionary];
        for (GCNobleModel *noble in self.nobleList) {
            [_nobleListMap setObject:noble forKey:@(noble.nobleId)];
        }
    }
    return _nobleListMap;
}

@end
