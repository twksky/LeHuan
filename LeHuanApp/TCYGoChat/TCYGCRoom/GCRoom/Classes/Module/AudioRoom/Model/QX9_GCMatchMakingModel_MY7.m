//
//  GCMatchMakingModel.m
//  GCRoom
//
//  Created by alfie on 2022/6/27.
//

#import "QX9_GCMatchMakingModel_MY7.h"

@implementation QX9_GCMatchMakingModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"infos" : @"blindDateChoose",
    };
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        @"infos" : [GCMatchMakingInfoModel class],
    };
}

@end

@implementation GCMatchMakingInfoModel


@end
