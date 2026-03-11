//
//  GCTVMessageContent.m
//  GCPublic
//
//  Created by xqh on 2022/6/28.
//

#import "GCTVMessageContent.h"
#import <GCPublic/GCCommonDatabase.h>

@implementation GCTVMessageContent


+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"gift"];
}

- (GCMessageType)msgType {
    return GCMessageType_AudioRoom;
}

- (GCGiftModel *)gift {
    if (!_gift && _giftId) {
        _gift = [GCCommonDatabase getGiftWithGid:_giftId];
    }
    return _gift;
}

@end
