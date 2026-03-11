//
//  GCPhotoListViewModel.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/21.
//

#import "TCYGCPhotoListViewModel.h"
#import <GCPublic/GCMomentModuleService.h>

@implementation TCYGCPhotoListCellItem

@end

@implementation GCPhotoListLayoutConfiguration

/// 动态图片类别布局默认配置
+ (instancetype)momentConfiguration {
    GCPhotoListLayoutConfiguration *config = [GCPhotoListLayoutConfiguration new];
    CGFloat height = ([UIScreen mainScreen].bounds.size.width - 99 - 12) / 3;
    config.itemSize = CGSizeMake(height, height);
    config.hSpacing = 6.f;
    config.vSpacing = 6.f;
    return config;
}

/// 动态发布图片类别布局默认配置
+ (instancetype)momentPublishConfiguration {
    GCPhotoListLayoutConfiguration *config = [GCPhotoListLayoutConfiguration new];
    CGFloat height = ([UIScreen mainScreen].bounds.size.width - 72 - 12) / 3;
    config.itemSize = CGSizeMake(height, height);
    config.hSpacing = 6.f;
    config.vSpacing = 6.f;
    return config;
}

@end

@implementation GCPhotoListViewModel

/// 添加新增图片入口（请确保已经items已经赋值完成后再调用）
- (GCPhotoListCellItem *)addNewImageEntranceItem {
    GCPhotoListCellItem *item = [GCPhotoListCellItem new];
    item.isAddType = YES;
    item.cornerRadius = 6.f;
    item.localImage = [GCMomentModuleService imageNamed:@"moment_icon_photo_add"];
    [self.items addObject:item];
    return item;
}

@end
