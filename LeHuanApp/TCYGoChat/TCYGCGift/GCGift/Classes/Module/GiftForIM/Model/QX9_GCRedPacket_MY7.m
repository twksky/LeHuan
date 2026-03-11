//
//  GCRedPacket.m
//  GCIM
//
//  Created by xqh on 2022/2/7.
//

#import "QX9_GCRedPacket_MY7.h"
#import <GCPublic/GCUserModel.h>


@implementation QX9_GCRedPacket_MY7

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"rId" : @"id"};
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"sender" : [GCUserModel class]};
}


@end


@implementation GCRedPacketInfo

+ (NSDictionary *)modelCustomPropertyMapper {
    return @{@"redPacket" : @"envelope"};
}

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"redPacket" : [QX9_GCRedPacket_MY7 class],
             @"receivers" : [GCRedPacketReciver class]};
}

@end


@implementation GCRedPacketReciver


+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"user" : [GCUserModel class]};
}

@end


@implementation GCReciveRedPacketInfo

+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"info" : [GCRedPacketInfo class]};
}

@end
