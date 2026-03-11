//
//  GCMomentNotificationModel.m
//  Pods
//
//  Created by HuanZheng on 2022/2/22.
//

#import "QX9_GCMomentNotificationModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCMomentNotificationModel_MY7

@end

@implementation TCYGCMomentNotificationListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCMomentNotificationListModel new], items): QX9_GCMomentNotificationModel_MY7.class,
    };
}

@end

@implementation GCMomentNotificationMark

@end
