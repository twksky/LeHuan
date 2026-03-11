//
//  GCRtcChannelModel.m
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//

#import "QX9_GCRtcChannelModel_MY7.h"

@implementation QX9_GCRtcChannelModel_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{
        @"roomId" : @"channelName",
        @"remoteToken" : @"targetToken",
    };
}

@end
