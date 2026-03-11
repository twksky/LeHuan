//
//  GCUserGiftCellItem.m
//  GCMine
//
//  Created by Yufei on 2022/1/25.
//

#import "QX9_GCUserGiftCellItem_MY7.h"
#import <GCPublic/GCCommonDatabase.h>

@implementation QX9_GCUserGiftCellItem_MY7
/// 数据转换
+ (NSArray <QX9_GCUserGiftCellItem_MY7 *> *)getGiftCellItemFrom:(NSArray <GCGiftWallGiftModel *> *)wallGiftArr {
    
    NSMutableArray *items = [NSMutableArray array];
    [wallGiftArr enumerateObjectsUsingBlock:^(GCGiftWallGiftModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:obj.giftId];
        QX9_GCUserGiftCellItem_MY7 *item = [QX9_GCUserGiftCellItem_MY7 new];
        item.giftId = obj.giftId;
        item.iconUrl = giftModel.staticSrc;
        item.name = giftModel.name;
        item.num =  obj.count;
        [items addObject:item];
    }];
    return [items copy];
}

@end

