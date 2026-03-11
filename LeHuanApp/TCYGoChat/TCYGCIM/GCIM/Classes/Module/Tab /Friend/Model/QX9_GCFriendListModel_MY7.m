//
//  GCFriendListModel.m
//  Pods
//
//  Created by HuanZheng on 2022/1/26.
//

#import "QX9_GCFriendListModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCPublic.h>


@implementation QX9_GCReqFriendListModel_MY7

@end

@implementation QX9_GCFriendModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        GCKeyPath([QX9_GCFriendModel_MY7 new], intimacy): @"intimacy.value",
        GCKeyPath([QX9_GCFriendModel_MY7 new], level): @"intimacy.level",
    };
}

@end

@implementation QX9_GCFriendListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCFriendListModel_MY7 new], items): QX9_GCFriendModel_MY7.class,
    };
}

@end
