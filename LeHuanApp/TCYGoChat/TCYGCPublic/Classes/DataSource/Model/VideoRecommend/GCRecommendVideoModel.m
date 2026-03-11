//
//  GCRecommendVideoModel.m
//  GCInteraction
//
//  Created by alfie on 2022/7/7.
//

#import "GCRecommendVideoModel.h"
#import <GCPublic/GCPublic.h>

@implementation GCRecommendVideoListModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"items" : [GCRecommendVideoModel class],
    };
}
@end

@interface GCRecommendVideoModel ()

/** 年龄 */
@property (nonatomic, copy) NSString      *age;

@end


@implementation GCRecommendVideoModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"url" : @"video",
    };
}

- (NSString *)age {
    if (!_age && self.user.birthDay > 0) {
        _age = [NSString stringWithFormat:@"%@岁", [NSDate getAgeWithTimeStap:self.user.birthDay]];
    }
    return _age;
}

@end

