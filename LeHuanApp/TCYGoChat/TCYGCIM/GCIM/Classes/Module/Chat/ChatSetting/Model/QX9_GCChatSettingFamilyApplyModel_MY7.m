//
//  GCChatSettingFamilyApplyModel.m
//  GCIM
//
//  Created by xqh on 2022/2/23.
//

#import "QX9_GCChatSettingFamilyApplyModel_MY7.h"

@implementation QX9_GCChatSettingFamilyApplyModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"applyId" : @"id",};
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"user" : [GCUserModel class]};
}


@end


@implementation GCChatSettingFamilyApplyList

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"records" : [QX9_GCChatSettingFamilyApplyModel_MY7 class]};
}

@end
