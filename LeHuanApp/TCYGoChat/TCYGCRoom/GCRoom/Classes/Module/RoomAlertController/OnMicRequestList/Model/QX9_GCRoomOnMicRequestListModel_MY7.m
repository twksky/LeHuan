//
//  GCRoomOnMicRequestListModel.m
//  Pods
//
//  Created by HuanZheng on 2022/6/22.
//

#import "QX9_GCRoomOnMicRequestListModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCRoomOnMicRequestUserModel_MY7

@end

@implementation QX9_GCRoomOnMicRequestListModel_MY7

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([QX9_GCRoomOnMicRequestListModel_MY7 new], items): QX9_GCRoomOnMicRequestUserModel_MY7.class,
    };
}

@end

