//
//  GCMatchMakingLevelModel.m
//  GCRoom
//
//  Created by alfie on 2022/6/29.
//

#import "QX9_GCMatchMakingLevelModel_MY7.h"

@implementation QX9_GCMatchMakingLevelModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items" : [GCMatchMakingLevelInfoModel class]
    };
}

- (void)setItems:(NSArray<GCMatchMakingLevelInfoModel *> *)items {
    if (_items == items) return;
    _items = [items sortedArrayUsingComparator:^NSComparisonResult(GCMatchMakingLevelInfoModel *obj1, GCMatchMakingLevelInfoModel *obj2) {
        return obj1.value > obj2.value ? NSOrderedDescending : NSOrderedAscending;
    }]; 
}
@end

@implementation GCMatchMakingLevelInfoModel
+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"levelId" : @"id",
    };
}
@end
