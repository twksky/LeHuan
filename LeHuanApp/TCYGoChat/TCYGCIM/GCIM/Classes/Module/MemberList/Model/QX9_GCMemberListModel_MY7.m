//
//  GCMemberListModel.m
// 
//
//  Created by HuanZheng on 2022/1/29.
//

#import "QX9_GCMemberListModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCFamilyDetailModel.h>

@implementation QX9_GCMemberListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCMemberListModel_MY7 new], members): GCFamilyMemberModel.class,
    };
}

@end


@implementation GCReqMemberListModel

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([GCReqMemberListModel new], gId): @"id",
    };
}

@end

@implementation GCReqMuteMemberModel


@end

@implementation GCReqSetMemberRoleModel


@end
