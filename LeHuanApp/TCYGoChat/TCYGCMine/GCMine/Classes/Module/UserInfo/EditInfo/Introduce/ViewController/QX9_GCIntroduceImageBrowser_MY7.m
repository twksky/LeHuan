//
//  GCIntroduceImageBrowser.m
//  GCMine
//
//  Created by pst on 2022/3/3.
//

#import "QX9_GCIntroduceImageBrowser_MY7.h"
#import <AFBrowser/AFBrowserViewController.h>
#import <GCPublic/GCPublic.h>
@interface QX9_GCIntroduceImageBrowser_MY7 ()<AFBrowserDelegate>
//浏览器
@property (nonatomic, weak) AFBrowserViewController *browser;

@end
@implementation QX9_GCIntroduceImageBrowser_MY7
/// 弹出浏览器
/// @param dataSource 数据源
/// @param currentIndex 默认展示第几个数据
- (void)browseWithDataSource:(NSMutableArray *)dataSource currentIndex:(NSUInteger)currentIndex{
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
    NSString *imageUrl = [self.dataSource objectAtIndex:index];
    AFBrowserItem *item = [AFBrowserItem itemWithImage:imageUrl coverImage:imageUrl width:0 height:0 size:0];
    return item;
}

- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index {
    if (self.getTransitionViewHandler) {
        return self.getTransitionViewHandler(index);
    }
    return nil;
}

/// 删除
- (void)browser:(AFBrowserViewController *)browser deleteActionAtIndex:(NSInteger)index completionDelete:(void (^)(void))completionDelete {
    WeakSelf(self);
    [MWAlerter alertCommonTitle:@"温馨提示" msg:@"确定删除这张图片吗" leftTitle:@"取消" leftAction:^{
            } rightTitle:@"确定" rightAction:^{
                StrongSelf(self);
                [self.dataSource removeObjectAtIndex:index];
                !self.deleteHandler ?: self.deleteHandler(index);
                if (self.dataSource.count == 0) {
                    [self.browser dismissViewControllerAnimated:YES completion:nil];
                } else {
                    completionDelete();
                }
            } hideWhenTouchOutside:YES];
    
}
@end
