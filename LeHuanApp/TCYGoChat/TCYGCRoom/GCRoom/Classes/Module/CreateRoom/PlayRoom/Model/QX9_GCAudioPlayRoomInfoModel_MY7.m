//
//  GCAudioPlayRoomInfoModel.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"

@implementation QX9_GCAudioPlayRoomInfoModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"roomId" : @"id",};
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"owner" : [GCUserModel class],};
    
}
@end

@implementation GCAudioPlayRoomDataInfoModel


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"info" : [QX9_GCAudioPlayRoomInfoModel_MY7 class],};
    
}
@end

