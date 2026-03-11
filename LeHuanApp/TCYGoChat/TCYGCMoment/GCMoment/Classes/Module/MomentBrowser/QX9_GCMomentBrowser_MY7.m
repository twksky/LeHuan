//
//  GCMomentBrowser.m
//  Pods
//
//  Created by HuanZheng on 2022/2/11.
//

#import "QX9_GCMomentBrowser_MY7.h"
#import <AFBrowser/AFBrowserViewController.h>
#import "QX9_GCMomentPhotosCellItem_MY7.h"
#import "QX9_GCMomentVideoCellItem_MY7.h"
#import "QX9_GCMomentBrowserSupplementView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"


@interface QX9_GCMomentBrowser_MY7 ()<AFBrowserDelegate>
//浏览器上的自定义view
@property (nonatomic, strong) QX9_GCMomentBrowserSupplementView_MY7 *supplementView;
//浏览器
@property (nonatomic, weak) AFBrowserViewController *browser;
//当前显示第几张图片
@property (nonatomic, assign) NSUInteger currentIndex;
//动态cellItem
@property (nonatomic, strong) GCMomentBaseCellItem *momentCellItem;
@end

@implementation QX9_GCMomentBrowser_MY7

/// 弹出浏览器
/// @param dataSource 数据源
/// @param currentIndex 默认展示第几个数据
/// @param type 浏览类型
- (void)browseWithDataSource:(NSArray *)dataSource currentIndex:(NSUInteger)currentIndex type:(GCMomentBrowserType)type {
    self.type = type;
    self.dataSource = [dataSource copy];
    self.currentIndex = currentIndex;
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(currentIndex).makeDelegate(self);
    AFBrowserViewController *browser = AFBrowserViewController.new.makeConfiguration(configuration);
    [browser browse];
    self.browser = browser;
}

/// 通过动态cellItem弹窗浏览器
/// @param item cellItem
/// @param currentIndex 默认展示第几个数据
- (void)browseWithMomentCellItem:(GCMomentBaseCellItem *)item currentIndex:(NSUInteger)currentIndex {
    if ([item isKindOfClass:QX9_GCMomentPhotosCellItem_MY7.class]) {
        QX9_GCMomentPhotosCellItem_MY7 *photoItem = (QX9_GCMomentPhotosCellItem_MY7 *)item;
        self.type = GCMomentBrowserTypePhoto;
        self.dataSource = [photoItem.photoList copy];
        
    } else if ([item isKindOfClass:QX9_GCMomentVideoCellItem_MY7.class]) {
        QX9_GCMomentVideoCellItem_MY7 *videoItem = (QX9_GCMomentVideoCellItem_MY7 *)item;
        self.type = GCMomentBrowserTypeVideo;
        self.dataSource = @[videoItem.video];
    } else {
        return;
    }
    self.currentIndex = currentIndex;
    self.momentCellItem = item;
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(currentIndex).makeDelegate(self);
    AFBrowserViewController *browser = AFBrowserViewController.new.makeConfiguration(configuration);
    [browser browse];
    self.browser = browser;
}

/// 更新自定义UI内容
- (void)updateSupplementView {
    [self.supplementView updateWithPraiseNum:self.momentCellItem.praiseNum isPraised:self.momentCellItem.isPraised pageNum:self.dataSource.count > 1 ? self.dataSource.count : 0 liked:self.momentCellItem.isLiked showLikeBtn:MWCache.user.userId != self.momentCellItem.userId];
}

/// 关闭浏览器
- (void)dismissBrowser:(BOOL)animated {
    [self.browser dismissViewControllerAnimated:animated completion:nil];
}

/// 在图片浏览器push到下个页面
- (void)pushCtl:(UIViewController *)ctl animated:(BOOL)animated {
    [self.browser.navigationController pushViewController:ctl animated:animated];
}

/// 获取真实的浏览器ctl
- (UIViewController *)getBrowserCtl {
    return self.browser;
}

/// 暂停播放视频
- (void)pauseVideo {
    [self.browser pauseCurrentPlayer];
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
        QX9_GCMomentPhotoModel_MY7 *model = [self.dataSource objectAtIndex:index];
        AFBrowserItem *item = [AFBrowserItem itemWithImage:model.url coverImage:model.thumbUrl width:model.width height:model.height size:0];
        return item;
    } else if (self.type == GCMomentBrowserTypeVideo) {
        QX9_GCMomentVideoModel_MY7 *model = [self.dataSource objectAtIndex:index];
        AFBrowserVideoItem *item = [AFBrowserItem itemWithVideo:model.url coverImage:model.coverUrl duration:model.duration width:model.width height:model.height];
        item.loop = YES;
        return item;
    }
    return nil;
}

/// 浏览器加载完成，可以在这里自定义浏览器的UI
- (void)viewDidLoadBrowser:(AFBrowserViewController *)browser {
    self.supplementView.frame = browser.view.bounds;
   // self.supplementView.backgroundColor = UIColor.redColor;
    
    [self.supplementView updateWithPraiseNum:self.momentCellItem.praiseNum isPraised:self.momentCellItem.isPraised pageNum:self.dataSource.count > 1 ? self.dataSource.count : 0 liked:self.momentCellItem.isLiked showLikeBtn:MWCache.user.userId != self.momentCellItem.userId];
    [browser.view addSubview:self.supplementView];
}

/// 监听滚动回调
- (void)browser:(AFBrowserViewController *)browser didScroll:(UIScrollView *)scrollView atIndex:(NSInteger)index {
    self.currentIndex = index;
    self.supplementView.pageControl.currentPage = index;
}

- (BOOL)browser:(AFBrowserViewController *)browser tapActionAtIndex:(NSInteger)index {
    self.supplementView.showSubViews = !self.supplementView.showSubViews;
    return NO;
}

- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index {
    if ([self.momentCellItem conformsToProtocol:@protocol(GCMomentCellBrowserProtocol)]) {
        return [((id<GCMomentCellBrowserProtocol>)self.momentCellItem) getPreViewingRelationViewWithIndex:index];
    }
    return nil;
}

/// 视频下载失败
- (void)browser:(AFBrowserViewController *)browser loadVideoFailed:(AFBrowserItem *)item error:(NSError *)error {
    
    if (error.code == MWDownloadBlockCode) {
        // 违规视频，更新状态
        if ([item.content isKindOfClass:NSString.class]) {
            NSMutableArray *array = [NSMutableArray arrayWithArray:MWCache.blockVideoUrls];
            [array addObject:item.content];
            MWCache.blockVideoUrls = array;
        }
    }
}

- (UINavigationController *)navigationControllerForBrowser:(AFBrowserViewController *)browser {
    return [[GCNavigationController alloc] initWithRootViewController:browser];
}

#pragma mark - Getter && Setter

- (QX9_GCMomentBrowserSupplementView_MY7 *)supplementView {
    if (!_supplementView) {
        _supplementView = [[QX9_GCMomentBrowserSupplementView_MY7 alloc] initWithFrame:CGRectZero];
        @weakify(self);
        _supplementView.backActionHandler = ^{
            @strongify(self);
            [self.browser dismissViewControllerAnimated:YES completion:nil];
        };
        _supplementView.rightActionHandler = ^{
            @strongify(self);
            !self.moreActionHandler ?: self.moreActionHandler(self.currentIndex);
        };
        _supplementView.praiseActionHandler = ^{
            @strongify(self);
            !self.praiseActionHandler ?: self.praiseActionHandler();
        };
        _supplementView.forwardActionHandler = ^{
            @strongify(self);
            !self.forwardActionHanlder ?: self.forwardActionHanlder(self.currentIndex);
        };
        _supplementView.likeActionHandler = ^{
            @strongify(self);
            !self.likeActionHandler ?: self.likeActionHandler();
        };
    }
    return _supplementView;
}

@end
