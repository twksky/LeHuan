//
//  UIScrollView+GCRefresh.m
//  GCPublic
//
//  Created by alfie on 2022/1/22.
//

#import "UIScrollView+GCRefresh.h"
#import "QX9_GCRefreshHeader_MY7.h"
#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

static const char *MOHidesFooterKey         = "MOHidesFooterKey";
static const char *MOHidesFooterWhenHasNoDataKey = "MOHidesFooterWhenHasNoDataKey";
static const char *MORefreshPositionKey     = "MORefreshPositionKey";
static const char *MORefreshLastPositionKey = "MORefreshLastPositionKey";
static const char *MORefreshPageKey         = "MORefreshPageKey";
static const char *MORefreshDefaultPageKey  = "MORefreshDefaultPageKey";
static const char *MORefreshLastPageKey     = "MORefreshLastPageKey";

@implementation UIScrollView (GCRefresh)

// 列表数据是否为空
static BOOL gc_isEmptyTableView(UITableView *tableView) {
    if (![tableView.dataSource respondsToSelector:@selector(tableView:numberOfRowsInSection:)]) return YES;
    NSInteger sections = 1;
    if ([tableView.dataSource respondsToSelector:@selector(numberOfSectionsInTableView:)]) {
        sections = [tableView.dataSource numberOfSectionsInTableView:tableView];
    }
    for (NSInteger section = 0; section < sections; section++) {
        NSInteger items = [tableView.dataSource tableView:tableView numberOfRowsInSection:section];
        if (items > 0) return NO;
    }
    return YES;
}

// 列表数据是否为空
static BOOL gc_isEmptyCollectionView(UICollectionView *collectionView) {
    if (![collectionView.dataSource respondsToSelector:@selector(collectionView:numberOfItemsInSection:)]) return YES;
    NSInteger sections = 1;
    if ([collectionView.dataSource respondsToSelector:@selector(numberOfSectionsInCollectionView:)]) {
        sections = [collectionView.dataSource numberOfSectionsInCollectionView:collectionView];
    }
    for (NSInteger section = 0; section < sections; section++) {
        NSInteger items = [collectionView.dataSource collectionView:collectionView numberOfItemsInSection:section];
        if (items > 0) return NO;
    }
    return YES;
}

#pragma mark - 上拉下拉
- (void)attachRefreshHeaderBlock:(GCRefreshBlock)block {
    
    if (!block) {
       self.mj_header = nil;
    } else {
        __weak typeof(self) weakSelf = self;
        QX9_GCRefreshHeader_MY7 *header = [QX9_GCRefreshHeader_MY7 headerWithRefreshingBlock:^{
            //解决内存泄漏问题
            objc_setAssociatedObject(weakSelf, MORefreshPageKey, @(weakSelf.defaultPagepos), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            objc_setAssociatedObject(weakSelf, MORefreshPositionKey, @(0), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            block();
        }];
        header.lastUpdatedTimeLabel.hidden = YES;
        header.stateLabel.hidden = YES;
        self.mj_header = header;
    }
}

- (void)attachRefreshFooterBlock:(GCRefreshBlock)block {
    
    if (!block) {
         self.mj_footer = nil;
    }  else {
        __weak typeof(self) weakSelf = self;
        MJRefreshAutoNormalFooter *footer = [MJRefreshAutoNormalFooter footerWithRefreshingBlock:^{
            objc_setAssociatedObject(weakSelf, MORefreshPageKey, @(weakSelf.page + 1), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
            block();
        }];
        footer.stateLabel.textColor = GCColor_Text1;
        [footer setTitle:@"没有更多数据了" forState:MJRefreshStateNoMoreData];
        self.mj_footer = footer;
        self.hidesFooterWhenHasNoData = YES;
    }
}

- (void)updateHidesFooter {
    if (self.hidesFooterWhenHasNoData) {
        if (self.mj_footer.alpha > 0) {
            if ([self isKindOfClass:UITableView.class]) {
                if (gc_isEmptyTableView((UITableView *)self)) {
                    self.mj_footer.alpha = 0;
                }
            } else if ([self isKindOfClass:UICollectionView.class]) {
                if (gc_isEmptyCollectionView((UICollectionView *)self)) {
                    self.mj_footer.alpha = 0;
                }
            }
        }
    }
}

#pragma mark - 请求成功
- (void)refreshSuccessWithHasNextPage:(BOOL)hasNext {
    [self.mj_header endRefreshing];
    if (!hasNext) {
        [self.mj_footer endRefreshingWithNoMoreData];
        if (self.hidesFooterWhenNoMoreData) {
            self.mj_footer.alpha = 0;
        } else {
            [self updateHidesFooter];
        }
    } else {
        if (self.hidesFooterWhenNoMoreData) {
            self.mj_footer.alpha = 1;
        }
        [self.mj_footer endRefreshing];
    }
    objc_setAssociatedObject(self, MORefreshLastPageKey, @(self.page), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, MORefreshLastPositionKey, @(self.nextPosition), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if ([self isKindOfClass:UITableView.class] || [self isKindOfClass:UICollectionView.class]) {
        [self performSelector:@selector(reloadData)];
    }
}

- (void)refreshSuccessWithNextPosition:(int64_t)nextPosition {
    if (nextPosition > 0) {
        self.nextPosition = nextPosition;
        [self refreshSuccessWithHasNextPage:YES];
    } else {
        [self refreshSuccessWithHasNextPage:NO];
    }
}


#pragma mark - 请求失败
- (void)refreshFailure {
    [self.mj_header endRefreshing];
    [self.mj_footer endRefreshing];
    [self updateHidesFooter];
    objc_setAssociatedObject(self, MORefreshPageKey, @(self.lastPage), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(self, MORefreshPositionKey, @(self.lastPosition),  OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}


#pragma mark - 添加属性
- (void)setNextPosition:(int64_t)nextPosition {
    objc_setAssociatedObject(self, MORefreshPositionKey, @(nextPosition), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (int64_t)nextPosition {
    NSNumber *position = objc_getAssociatedObject(self, MORefreshPositionKey);
    return position.longLongValue;
}

- (int64_t)lastPosition {
    NSNumber *position = objc_getAssociatedObject(self, MORefreshLastPositionKey);
    return position.longLongValue;
}

- (void)setPage:(NSInteger)page {
    objc_setAssociatedObject(self, MORefreshPageKey, @(page), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (NSInteger)page {
    NSNumber *pageNumber = objc_getAssociatedObject(self, MORefreshPageKey);
    if (nil == pageNumber) {
        pageNumber = @(self.defaultPagepos);
        objc_setAssociatedObject(self, MORefreshPageKey, pageNumber, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return pageNumber.integerValue;
}

- (void)setDefaultPagepos:(NSInteger)defaultPagepos {
    objc_setAssociatedObject(self, MORefreshDefaultPageKey, @(defaultPagepos), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (NSInteger)defaultPagepos {
    NSNumber *pageNumber = objc_getAssociatedObject(self, MORefreshDefaultPageKey);
    if (!pageNumber) return 1;
    return pageNumber.integerValue;
}

- (NSInteger)lastPage {
    NSNumber *pageNumber = objc_getAssociatedObject(self, MORefreshLastPageKey);
    if (nil == pageNumber) {
        pageNumber = @(self.defaultPagepos);
        objc_setAssociatedObject(self, MORefreshLastPageKey, pageNumber, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return pageNumber.integerValue;
}

- (void)setHidesFooterWhenNoMoreData:(BOOL)hidesFooterWhenNoMoreData {
    objc_setAssociatedObject(self, MOHidesFooterKey, @(hidesFooterWhenNoMoreData), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (BOOL)hidesFooterWhenNoMoreData {
    NSNumber *hidesFooter = objc_getAssociatedObject(self, MOHidesFooterKey);
    if (!hidesFooter) {
        objc_setAssociatedObject(self, MOHidesFooterKey, @(YES), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return YES;
    }
    return hidesFooter.boolValue;
}

- (void)setHidesFooterWhenHasNoData:(BOOL)hidesFooterWhenHasNoData {
    if (self.hidesFooterWhenHasNoData != hidesFooterWhenHasNoData) {
        objc_setAssociatedObject(self, MOHidesFooterWhenHasNoDataKey, @(hidesFooterWhenHasNoData), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self updateHidesFooter];
    }
}
- (BOOL)hidesFooterWhenHasNoData {
    NSNumber *hidesFooter = objc_getAssociatedObject(self, MOHidesFooterWhenHasNoDataKey);
    return hidesFooter.boolValue;
}



@end
