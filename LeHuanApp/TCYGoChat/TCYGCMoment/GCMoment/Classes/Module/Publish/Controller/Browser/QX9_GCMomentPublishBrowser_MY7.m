//
//  GCMomentPublishBrowser.m
//  Pods
//
//  Created by HuanZheng on 2022/2/17.
//

#import "QX9_GCMomentPublishBrowser_MY7.h"
#import <AFBrowser/AFBrowserViewController.h>
#import "TCYGCPhotoListViewModel.h"
#import <GCPublic/GCVideoModel.h>

@interface QX9_GCMomentPublishBrowser_MY7 ()<AFBrowserDelegate>
//浏览器
@property (nonatomic, weak) AFBrowserViewController *browser;
@end

@implementation QX9_GCMomentPublishBrowser_MY7

/// 弹出浏览器
/// @param dataSource 数据源
/// @param currentIndex 默认展示第几个数据
/// @param type 浏览类型
- (void)browseWithDataSource:(NSMutableArray *)dataSource currentIndex:(NSUInteger)currentIndex type:(GCMomentBrowserType)type {
    self.type = type;
    self.dataSource = dataSource;
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new
        .makeSelectedIndex(currentIndex)
        .makeDelegate(self)
        .makeBrowserType(AFBrowserTypeDelete)
        .makePageControlType(AFPageControlTypeText);
    AFBrowserViewController *browser = AFBrowserViewController.new.makeConfiguration(configuration);
    [browser browse];
    self.browser = browser;
}

#pragma mark - AFBrowserDelegate

/**
 * @brief 返回item的数量
 */
- (NSInteger)numberOfItemsInBrowser:(AFBrowserViewController *)browser {
    return self.dataSource.count;
}

/**
 * @brief 构造item数据源，AFBrowser会自动缓存item
 */
- (AFBrowserItem *)browser:(AFBrowserViewController *)browser itemForBrowserAtIndex:(NSInteger)index {
    if (self.type == GCMomentBrowserTypePhoto) {
        GCPhotoListCellItem *model = [self.dataSource objectAtIndex:index];
        AFBrowserItem *item = [AFBrowserItem itemWithImage:model.localImage coverImage:model.localImage width:0 height:0 size:0];
        return item;
    } else if (self.type == GCMomentBrowserTypeVideo) {
        GCVideoModel *model = [self.dataSource objectAtIndex:index];
        AFBrowserItem *item = [AFBrowserItem itemWithVideo:model.src coverImage:model.cover duration:model.duration width:model.width height:model.height];
        return item;
    }
    return nil;
}

- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index {
    if (self.getTransitionViewHandler) {
        return self.getTransitionViewHandler(index);
    }
    return nil;
}

/// 删除
- (void)browser:(AFBrowserViewController *)browser deleteActionAtIndex:(NSInteger)index completionDelete:(void (^)(void))completionDelete {
    [self.dataSource removeObjectAtIndex:index];
    !self.deleteHandler ?: self.deleteHandler(index);
    if (self.dataSource.count == 0) {
        [self.browser dismissViewControllerAnimated:YES completion:nil];
    } else {
        completionDelete();
    }
}

@end
