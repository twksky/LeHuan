//
//  QX9_GCCommomMomentModel_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/3/5.
//

#import "QX9_GCCommomMomentModel_MY7.h"

@implementation QX9_GCCommomMomentModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"momentId" : @"id"};
}



+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{
        @"pictures" : [GCPhotoModel class],
        @"owner": [TAUserModel class],
        @"location" : [GCLocationModel class],
        @"video" : [GCVideoModel class],
        
    };
}
@end
