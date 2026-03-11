//
//  GCOssModel.m
//  GCPublic
//
//  Created by apple on 2022/1/28.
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
        @"buckets" : GCOssBucketModel.class,
        @"fileDir" :GCOssRouterModel.class,
    };
}
/// 判断是否过期
- (BOOL)isExpired{
    return NO;
}


- (NSString *)getResourceType:(NSInteger)ossBucketType
{
    NSString *resourcePath = nil;
    
    for (GCOssRouterModel *model in self.fileDir) {
        
        if(model.type == ossBucketType){
            resourcePath = model.path;
            break;
        }
    }
    
    if(!resourcePath){
        resourcePath = @"common";
    }
    return resourcePath;
}

@end

@implementation GCOssBucketModel

@end

@implementation GCOssTokenModel

@end


@implementation GCOssRouterModel



@end
