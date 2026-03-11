//
//  GCGiftAlertViewModel.m
//  GCPublic
//
//  Created by HuanZheng on 2022/1/24.
//

#import "GCGiftAlertViewModel.h"
#import "MWCache+Disk.h"
#import "GCGiftModel.h"

@implementation QX9_GCGiftAlertCountSelectItem_MY7

@end

@implementation GCGiftAlertViewModel

#pragma mark - Getter && Setter

- (NSArray<QX9_GCGiftAlertCountSelectItem_MY7 *> *)items {
    if (!_items) {
        NSMutableArray *array = [NSMutableArray array];
        [MWCache.giftSendCountList enumerateObjectsUsingBlock:^(GCGiftCountConfigModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            QX9_GCGiftAlertCountSelectItem_MY7 *item = [QX9_GCGiftAlertCountSelectItem_MY7 new];
            item.count = obj.num;
            item.title = obj.name;
            [array addObject:item];
        }];
        [array sortUsingComparator:^NSComparisonResult(QX9_GCGiftAlertCountSelectItem_MY7*  _Nonnull obj1, QX9_GCGiftAlertCountSelectItem_MY7*  _Nonnull obj2) {
            return obj1.count < obj2.count;
        }];
        QX9_GCGiftAlertCountSelectItem_MY7 *item = [QX9_GCGiftAlertCountSelectItem_MY7 new];
        item.count = 0;
        item.title = @"其他数量";
        [array addObject:item];
        _items = [array copy];
    }
    return _items;
}

- (void)setCount:(NSUInteger)count {
    _count = count;
    _coinCount = @(count * self.uintCoinCount / 100).stringValue;
    _effect = [NSString stringWithFormat:@"亲密度+%.1f", count * self.intimacyProportion * 1.0 / 100];
    _coinCount = @"";
    _effect = @"";
}

@end
