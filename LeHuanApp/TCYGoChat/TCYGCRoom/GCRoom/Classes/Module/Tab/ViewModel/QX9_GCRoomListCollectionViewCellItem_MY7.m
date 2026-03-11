//
//  GCRoomListCollectionViewCellItem.m
//  Pods
//
//  Created by HuanZheng on 2022/6/20.
//

#import "QX9_GCRoomListCollectionViewCellItem_MY7.h"
#import "NSString+Extension.h"

@interface QX9_GCRoomListCollectionViewCellItem_MY7 () {
    NSString *__bgColorStr;
}

@end

@implementation QX9_GCRoomListCollectionViewCellItem_MY7

- (NSString *)bgColorStr {
    if (!__bgColorStr) {
        NSArray *colors = @[@"#FFEDD2", @"#C7FBD5", @"#D2EAFF", @"#FFE3EA", @"#EBD2FF"];
        NSInteger randIndex = self.itemId % 5;
        __bgColorStr = colors[randIndex];
    }
    return __bgColorStr;
}

- (void)setOnlineNums:(NSInteger)onlineNums {
    if (onlineNums < 1000) {
        _onlineNums = onlineNums;
    } else {
        _onlineNums = 999;
    }
}

- (void)setIconUrl:(NSString *)iconUrl {
    _iconUrl = [iconUrl gc_imageUrlWithQuality:40];
}

- (void)setAvatarUrls:(NSArray<NSString *> *)avatarUrls {
    NSMutableArray *urls = [NSMutableArray array];
    [avatarUrls enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [urls addObject:[obj gc_imageUrlWithQuality:20]];
    }];
    _avatarUrls = urls.copy;
}

@end
