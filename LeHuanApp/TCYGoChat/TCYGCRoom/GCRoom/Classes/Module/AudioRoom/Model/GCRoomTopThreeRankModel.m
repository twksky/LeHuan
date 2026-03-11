//
//  GCRoomTopThreeRankModel.m
//  GCRoom
//
//  Created by HuanZheng on 2022/4/29.
//

#import "GCRoomTopThreeRankModel.h"
#import <GCPublic/GCPublic.h>

@implementation GCRoomTopThreeRankModel

+ (NSDictionary *)modelContainerPropertyGenericClass {
    return @{
        GCKeyPath([GCRoomTopThreeRankModel new], topThree): GCAudioRoomRankItem.class,
    };
}

@end
