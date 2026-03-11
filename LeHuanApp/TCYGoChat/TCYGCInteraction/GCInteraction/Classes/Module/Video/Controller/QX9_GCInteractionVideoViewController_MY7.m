//
//  GCInteractionVideoViewController.m
//  GCInteraction
//
//  Created by alfie on 2022/7/5.
//

#import "QX9_GCInteractionVideoViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCInteractionVideoCollectionViewCell_MY7.h"
#import <GCPublic/GCRecommendVideoModel.h>

@interface QX9_GCInteractionVideoViewController_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource, MWPageStateDelegate>

/** CollectionView */
@property (nonatomic, strong) UICollectionView    *collectionView;

/** 我想被推荐按钮 */
@property (nonatomic, strong) UIButton            *recommendBtn;

/** 数据源 */
@property (nonatomic, strong) NSMutableArray <GCRecommendVideoModel *>  *data;

/** 记录当前正在播放视频的indexPath */
@property (nonatomic, strong) NSIndexPath         *playingIndexPath;

/** 记录滚动的终点 */
@property (nonatomic, assign) CGPoint             endPoint;

/** 记录上次刷新的时间 */
@property (nonatomic, assign) int64_t             refreshTime;

@end


@implementation QX9_GCInteractionVideoViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self configSubViews];
    // 请求数据
    [self getRecommendVideoList];
    [self getRecommendInfo:NO];
    // 视频申请审核通过，刷新状态
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedVideoRecommendAgreeMsg) name:GCNotification_DidReceivedVideoRecommendAgreeMsg object:nil];
}

/// 页面出现，需要重新播放视频
- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    // 刷新视频列表
    if (![self refreshDataIfNeeded]) {
        // 如果不需要刷新，则恢复播放（页面消失时会停止播放器）
        [self playVideo];
    }
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    
}


#pragma mark - Getter
/// 数据源
- (NSMutableArray<GCRecommendVideoModel *> *)data {
    if (!_data) {
        _data = NSMutableArray.array;
    }
    return _data;
}

/// collectionView
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        CGFloat item_W = (int)((Screen_W - 16*2 - 11)/2);
        layout.itemSize = CGSizeMake(item_W, item_W);
        layout.sectionInset = UIEdgeInsetsMake(6, 16, 50, 16);
        _collectionView = [[UICollectionView alloc] initWithFrame:self.view.bounds collectionViewLayout:layout];
        [_collectionView registerClass:QX9_GCInteractionVideoCollectionViewCell_MY7.class forCellWithReuseIdentifier:@"GCInteractionVideoCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.backgroundColor = UIColor.clearColor;
        [self.view addSubview:_collectionView];
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _collectionView;
}

/// 我想被推荐按钮
- (UIButton *)recommendBtn {
    if (!_recommendBtn) {
        _recommendBtn = [[[[[UIButton.new makeImage:[GCInteractionModuleService imageNamed:@"interaction_video_recommend"]] makeTitle:@"我想被推荐"] makeTitleFont:GCFont_Regular(14)] makeTitleColor:GCColor_Main] makeBackgroundColor:GCColor_Text7];
        [_recommendBtn layoutButtonWithEdgeInsetsStyle:(GCButtonEdgeInsetsStyleLeft) imageTitleSpace:4];
        [_recommendBtn addTarget:self action:@selector(recommendAction) forControlEvents:UIControlEventTouchUpInside];
        [_recommendBtn roundCornerRadius:17 borderWidth:1 borderColor:[GCColor_Text1 colorWithAlphaComponent:0.1]];
        [self.view addSubview:_recommendBtn];
        [_recommendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.bottom.offset(-10);
            make.width.offset(130);
            make.height.offset(34);
        }];
    }
    return _recommendBtn;
}


#pragma mark - 更新UI
/// 配置UI
- (void)configSubViews {
    
    self.view.backgroundColor = UIColor.clearColor;
    
    // pagestate
    self.collectionView.makePageState(MWPageStateEmptyData).title(@"暂时没有推荐的人哦~").image([GCInteractionModuleService imageNamed:@"interaction_video_emptyData"]);
    self.collectionView.pageStateDelegate = self;
    
    // collectionView
    __weak typeof(self) weakSelf = self;
    [self.collectionView attachRefreshHeaderBlock:^{
        [weakSelf getRecommendVideoList];
        [weakSelf getRecommendInfo:NO];
    }];
    [self.collectionView attachRefreshFooterBlock:^{
        [weakSelf getRecommendVideoList];
    }];
}

/// 更新按钮状态
- (void)updateRecommendBtnStatus:(GCRecommendApplyModel *)model {
    // 不可申请状态，隐藏推荐按钮
    if (model.latestApplyStatus == GCApplyVideoRecommendStatusNoAuth) {
        MWRemoveView(_recommendBtn);
        return;
    }
    // 存在视频，代表之前进入过推荐池，无论当前是什么状态都不展示按钮
    if (model.passVideo.url.length) {
        MWRemoveView(_recommendBtn);
        return;
    }
    // 展示按钮
    [self recommendBtn];
}


#pragma mark - UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.data.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCInteractionVideoCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCInteractionVideoCollectionViewCell" forIndexPath:indexPath];
    [cell attachData:self.data[indexPath.row] atIndexPath:indexPath];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    UIViewController *userInfoVc = [GCMineModuleService getUserInfoViewController:self.data[indexPath.row].user.userId withFromType:(GCUserDetailFromTypeInteractionVideo)];
    [self.navigationController pushViewController:userInfoVc animated:YES];
}


#pragma mark - UIScrollViewDelegate
- (void)scrollViewWillEndDragging:(UIScrollView *)scrollView withVelocity:(CGPoint)velocity targetContentOffset:(inout CGPoint *)targetContentOffset {
    self.endPoint = *targetContentOffset;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self scrollViewDidScroll:scrollView];
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    // 数据量小于两条的情况，不需要做视频切换处理
    if (self.data.count < 2) return;
    // 当前播放的视频，仍处于可见状态，则不做处理
    if (self.isPlayingIndexPathVisible) return;
    // 当前播放视频已移出屏幕，此时计算下一条要播放视频的位置
    if (scrollView.decelerating && !scrollView.dragging) {
        // 处于惯性滚动时，判断当前偏移量与终点的距离，超过30则认为处于快速滑动中，不播放视频
        if (fabs(scrollView.contentOffset.y - self.endPoint.y) > 30) return;
        // 惯性滑动即将停止，此时进行计算位置，并播放视频
        [self playNextVideo];
        return;
    }
    // 非惯性滚动
    [self playNextVideo];
}


#pragma mark - 请求数据
/// 获取视频列表
- (void)getRecommendVideoList {
    __weak typeof(self) weakSelf = self;
    [[[[[[self.api makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRecommendVideoListModel.class] makeCompletionQueue:dispatch_get_global_queue(0, 0)] makeSuccessHandler:^(MWResponseModel *response) {
        // 请求成功，添加数据
        GCRecommendVideoListModel *data = response.data;
        if (weakSelf.collectionView.nextPosition == 0) {
            weakSelf.playingIndexPath = nil;
            [weakSelf.data removeAllObjects];
            [weakSelf.data addObjectsFromArray:data.items];
        } else {
            // 去重逻辑
            for (GCRecommendVideoModel *model in data.items) {
                BOOL addModel = YES;
                for (GCRecommendVideoModel *hasModel in weakSelf.data) {
                    if (model.user.userId == hasModel.user.userId) {
                        addModel = NO;
                        break;
                    }
                }
                if (addModel) [weakSelf.data addObject:model];
            }
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.refreshTime = ServerTimestamp;
            [weakSelf.collectionView refreshSuccessWithNextPosition:data.nextPos];
            [weakSelf.collectionView layoutIfNeeded];
            [weakSelf playVideo];
            [weakSelf.collectionView setPageStateWithResponseCode:response.code hasData:weakSelf.data.count userInfo:nil];
        });

    }] makeFailureHandler:^(MWResponseModel *response) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakSelf.collectionView refreshFailure];
            [weakSelf.collectionView setPageStateWithResponseCode:response.code hasData:weakSelf.data.count userInfo:nil];
        });
    }] getRecommendVideoListWithPosition:self.collectionView.nextPosition];
}

/// 超过10分钟刷新页面
- (BOOL)refreshDataIfNeeded {
    if (!self.refreshTime) return NO;
    if (ServerTimestamp - self.refreshTime >= 600000) {
        [self.collectionView.mj_header beginRefreshing];
        return YES;
    }
    return NO;
}

/// 获取自己的视频推荐信息
- (void)getRecommendInfo:(BOOL)useCache {
    __weak typeof(self) weakSelf = self;
    [[[GCApi.new makeDataClass:GCRecommendApplyModel.class] makeSuccessHandler:^(MWResponseModel *response) {

        // 通过申请状态，更新推荐按钮是否显示
        GCRecommendApplyModel *model = response.data;
        [weakSelf updateRecommendBtnStatus:model];
        
    }] getVideoRecommendInfoWithUserId:MWCache.user.userId useCache:useCache];
}


#pragma mark - 播放/暂停视频
// 判断当前播放的Cell是否仍在屏幕中
- (BOOL)isPlayingIndexPathVisible {
    CGFloat item_H = (int)((Screen_W - 16*2 - 11)/2);
//    if (!self.playingIndexPath) return NO;
//    NSArray *indexPathsForVisibleItems = self.collectionView.indexPathsForVisibleItems;
//    return [indexPathsForVisibleItems containsObject:self.playingIndexPath];
    
    // 要完整展示的才行
    UICollectionViewCell *cell = [self.collectionView cellForItemAtIndexPath:self.playingIndexPath];
    if (!cell) return NO;
    // Cell移出屏幕，处于屏幕上方位置
    if (CGRectGetMaxY(cell.frame) - self.collectionView.contentOffset.y < item_H) {
        return NO;
    }
    // Cell移出屏幕，处于屏幕下方位置
    if (cell.y - self.collectionView.contentOffset.y > (self.collectionView.height - item_H)) {
        return NO;
    }
    return YES;
}

/// 暂停当前视频
- (void)pauseVideo {
    QX9_GCInteractionVideoCollectionViewCell_MY7 *cell = (QX9_GCInteractionVideoCollectionViewCell_MY7 *)[self.collectionView cellForItemAtIndexPath:self.playingIndexPath];
    [cell pauseVideo]; 
}

/// 播放当前视频
- (void)playVideo {
    if (self.playingIndexPath) {
        QX9_GCInteractionVideoCollectionViewCell_MY7 *cell = (QX9_GCInteractionVideoCollectionViewCell_MY7 *)[self.collectionView cellForItemAtIndexPath:self.playingIndexPath];
        __weak typeof(self) weakSelf = self;
        NSIndexPath *indexPath = self.playingIndexPath;
        [cell playVideo:^(NSError *error) {
            // 播放结束，切换Item播放
            if (indexPath == weakSelf.playingIndexPath) {
                [weakSelf playNextVideo];
            }
        }];
    } else {
        [self playNextVideo];
    }
}

/// 播放下一个视频
- (void)playNextVideo {
    // 将屏幕中可见的indexPath进行升序排序
    NSArray <NSIndexPath *> *indexPathsForVisibleItems = self.collectionView.indexPathsForVisibleItems;
    if (!indexPathsForVisibleItems.count) return;

    // 只有一个视频，就直接播放
    if (indexPathsForVisibleItems.count == 1) {
        self.playingIndexPath = indexPathsForVisibleItems.firstObject;
        [self playVideo];
        return;
    }
    NSMutableArray *indexPaths = [indexPathsForVisibleItems sortedArrayUsingComparator:^NSComparisonResult(NSIndexPath *obj1, NSIndexPath *obj2) {
        return obj1.item > obj2.item ? NSOrderedDescending : NSOrderedAscending;
    }].mutableCopy;
    if (indexPaths.count > 2) {
        BOOL removeMin = YES;
        BOOL removeMax = YES;
        // 滚动屏幕最上方时，不对最小的进行剔除
        if (self.collectionView.isDecelerating && !self.collectionView.isDragging) {
            if (self.endPoint.y <= 1) removeMin = NO;
        } else {
            if (self.collectionView.contentOffset.y <= 1) removeMin = NO;
        }
        // 滚动屏幕最下方时，不对最大的进行剔除
        if (self.collectionView.contentSize.height - self.endPoint.y - self.collectionView.height < 1) removeMax = NO;
        // 剔除index最小的两个item
        if (removeMin && indexPathsForVisibleItems.count > 2) {
            [indexPaths removeObjectAtIndex:0];
            [indexPaths removeObjectAtIndex:0];
        }
        // 剔除index最大的两个item
        if (removeMax && indexPathsForVisibleItems.count > 2) {
            [indexPaths removeLastObject];
            [indexPaths removeLastObject];
        }
    }
    // 剔除后，从剩余的item中随机取出一个来播放
    uint32_t index = arc4random_uniform(indexPaths.count);
    NSInteger currentRow = self.playingIndexPath.row;
    self.playingIndexPath = indexPaths[index];
    if (currentRow == self.playingIndexPath.row && indexPaths.count > 1) {
        index > 0 ? index -- : index ++;
        self.playingIndexPath = indexPaths[index];
    }
    [self playVideo];
}


#pragma mark - 事件
/// 我想被推荐
- (void)recommendAction {
    GCUserModel *user = MWCache.user;
    // 封禁提示
    if (user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }
    [GCInteractionModuleService jump2ApplyVideoRecommendController:self];
}


#pragma mark - 通知
- (void)didReceivedVideoRecommendAgreeMsg {
    [self getRecommendInfo:YES];
}


#pragma mark - MWPageStateDelegate
/// 按钮点击事件回调
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    [self.collectionView.mj_header beginRefreshing];
}

- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    make.backgroundColor(UIColor.clearColor);
}

@end
