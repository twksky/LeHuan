//
//  GCTVMessageContent.m
//  GCPublic
//
//  Created by xqh on 2022/6/28.
//

#import "GCTVMessageContent.h"
#import "GCCommonDatabase.h"

@implementation GCTVMessageContent


+ (NSArray<NSString *> *)modelPropertyBlacklist {
    return @[@"gift"];
}

- (GCGiftModel *)gift {
    if (!_gift && _giftId) {
        _gift = [GCCommonDatabase getGiftWithGid:_giftId];
    }
    return _gift;
}

@end
