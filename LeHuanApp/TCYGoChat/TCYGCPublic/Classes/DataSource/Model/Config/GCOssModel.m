//
//  GCOssModel.m
//  GCPublic
//
//  Created by alfie on 2022/1/28.
//

#import "GCOssModel.h"
#import "GCPublic.h"

@implementation GCOssModel

+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"isUpdateSuccess"];
}

@end

@implementation GCOssConfigModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"buckets" : GCOssBucketModel.class
    };
}
/// 判断是否过期
- (BOOL)isExpired{
    return ServerTimestamp >= self.token.expireIn;
}

@end

@implementation GCOssBucketModel

@end

@implementation GCOssTokenModel

@end
