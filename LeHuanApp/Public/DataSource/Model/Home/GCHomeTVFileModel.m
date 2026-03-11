//
//  GCHomeTVFileModel.m
//  GCPublic
//
//  Created by pst on 2022/6/27.
//

#import "GCHomeTVFileModel.h"

@implementation GCHomeTVFileModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"fileId" : @"id",
        @"fileUrl" : @"url",
    };
}

@end

@implementation GCHomeTVFileItemsModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items": [GCHomeTVFileModel class],
    };
}
@end

