//
//  GCChatBarModel.m
//  GCIM
//
//  Created by alfie on 2022/3/29.
//

#import "QX9_GCChatBarModel_MY7.h"

@implementation QX9_GCChatBarModel_MY7


- (NSMutableArray <GCChatBarMoreItem *> *)moreItems {
    if (!_moreItems) {
        _moreItems = NSMutableArray.array;
    }
    return _moreItems;
}

/// 更多视图的高度
- (CGFloat)more_H {
    int lines = (int)(self.moreItems.count / self.maxLineItems);
    if (self.moreItems.count % self.maxLineItems > 0) lines++;
    return lines * 80;
}

@end



@implementation GCChatBarMoreItem

/// 构造方法
+ (instancetype)itemWithType:(GCChatBarMoreItemType)type title:(NSString *)title image:(UIImage *)image {
    GCChatBarMoreItem *item = GCChatBarMoreItem.new;
    item.type = type;
    item.title = title;
    item.image = image;
    return item;
}

/// 活动数据构造方法
+ (instancetype)itemWithActivity:(QX9_GCChatActivityModel_MY7 *)activity {
    GCChatBarMoreItem *item = GCChatBarMoreItem.new;
    item.type = GCChatBarMoreItemTypeActivity;
    item.activity = activity;
//    item.title = title;
//    item.image = image;
    return item;
}

@end
