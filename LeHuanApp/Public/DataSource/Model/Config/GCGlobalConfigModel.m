//
//  GCGlobalConfigModel.m
//  GCPublic
//
//  Created by apple on 2022/1/17.
//



@implementation GCGlobalConfigModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"videoRtcSwitch" : @"videoCall",
        @"incomeSwitch" : @"income",
        
    };
}

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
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
