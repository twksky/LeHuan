//
//  MWLottieLayout.m
//  MWLottieExtension
//
//  Created by apple on 2022/4/8.
//

#import "MWLottieLayout.h"

@interface MWLottieLayout ()

/** items */
@property (nonatomic, strong) NSMutableDictionary <NSString *, MWLottieLayoutItem *> *items;

/** 是否使用自定义布局 */
@property (nonatomic, assign) BOOL            isCustomLayout;

@end

@implementation MWLottieLayout

- (instancetype)init {
    if (self = [super init]) {
        self.scale = 1;
    }
    return self;
}

/// 保存Item
- (NSMutableDictionary<NSString *,MWLottieLayoutItem *> *)items {
    if (!_items) {
        _items = NSMutableDictionary.dictionary;
    }
    return _items;
}

/// 设置layer的布局模型
- (void)setLayoutItem:(MWLottieLayoutItem *)item forLayer:(NSString *)layerName {
    if (!layerName.length) return;
    if (item.position != MWLottieLayoutPositionNone) self.isCustomLayout = YES;
    [self.items setValue:item forKey:layerName];
}

/// 获取layer的布局模型，如果未设置过，则返回nil
- (MWLottieLayoutItem *)layoutItemForLayer:(NSString *)layerName {
    if (!layerName.length) return nil;
    return [self.items valueForKey:layerName];
}

/// 获取所有自定义布局Layer
- (NSArray <NSString *> *)allLayers {
    return self.items.allKeys;
}

/// 获取所有自定义布局Item
- (NSArray <MWLottieLayoutItem *> *)allItems {
    return self.items.allValues;
}

@end
