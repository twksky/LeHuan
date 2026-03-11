//
//  QX9_GCVideoListModel_MY7.m
//  GCIM
//
//  Created by Apple on 2023/7/6.
//

#import "QX9_GCVideoListModel_MY7.h"

@implementation QX9_GCVideoListModel_MY7


+ (NSDictionary *)modelCustomPropertyMapper {
    
    return @{
        @"videoUrl" : @[@"vedioUrl", @"videoUrl"],
        @"videoPic" : @[@"vedioPic", @"videoPic"]
    };
}


@end



@implementation QX9_GCVideoShowResponseModel_MY7

+ (nullable NSDictionary<NSString *, id> *)modelContainerPropertyGenericClass {
    return @{
        @"users" :[QX9_GCVideoListModel_MY7 class],
    };
}



@end
