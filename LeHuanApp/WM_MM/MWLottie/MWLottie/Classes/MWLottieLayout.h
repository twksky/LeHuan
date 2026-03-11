//
//  MWLottieLayout.h
//  MWLottieExtension
//
//  Created by apple on 2022/4/8.
//
//  自定义布局控制

#import <Foundation/Foundation.h>
#import "MWLottieLayoutItem.h"


@interface MWLottieLayout : NSObject

/** 缩放倍数，默认1 */
@property (nonatomic, assign) CGFloat           scale;

/** 是否镜像翻转，默认false */
@property (nonatomic, assign) BOOL              isMirror;

/// 设置layer的布局模型
- (void)setLayoutItem:(MWLottieLayoutItem *)item forLayer:(NSString *)layerName;

/// 获取layer的布局模型，如果未设置过，则返回nil
- (MWLottieLayoutItem *)layoutItemForLayer:(NSString *)layerName;

/// 获取所有自定义布局Layer
- (NSArray <NSString *> *)allLayers;

/// 获取所有自定义布局Item
- (NSArray <MWLottieLayoutItem *> *)allItems;

@end



