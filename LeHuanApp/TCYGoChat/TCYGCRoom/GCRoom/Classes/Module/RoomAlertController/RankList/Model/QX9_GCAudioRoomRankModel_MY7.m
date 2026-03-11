//
//  GCAudioRoomRankModel.m
//  Pods
//
//  Created by HuanZheng on 2022/4/6.
//

#import "QX9_GCAudioRoomRankModel_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCReqAuidoRoomRankModel_MY7

@end

@implementation QX9_GCAudioRoomRankModel_MY7

@end

@implementation GCAudioRoomRankListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCAudioRoomRankListModel new], rankList): QX9_GCAudioRoomRankModel_MY7.class,
    };
}

@end

@implementation GCAudioRoomOnlineListModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCAudioRoomOnlineListModel new], users): GCUserModel.class,
    };
}

@end
