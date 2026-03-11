//
//  GCGiftWallViewController.m
//  GCGift
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCGiftWallViewController_MY7.h"
#import "QX9_GCGiftWallCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "QX9_GCGiftWallHeaderView_MY7.h"
#import "QX9_GCGiftWallHeaderItem_MY7.h"
#import <GCPublic/MWAlerter+GCExtension.h>
#import <GCPublic/GCGiftAlertViewModel.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCApi+Gift.h>
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/UIScrollView+GCRefresh.h>
#import <GCPublic/GCCommonDatabase.h>

@interface QX9_GCGiftWallViewController_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource>
//背景
@property (nonatomic, strong) UIImageView *bgView;
//礼物列表view
@property (nonatomic, strong) UICollectionView *collectionView;
//礼物列表model
@property (nonatomic, strong) NSMutableArray<QX9_GCGiftWallCellItem_MY7 *> *giftItemList;
//头部数据item
@property (nonatomic, strong) QX9_GCGiftWallHeaderItem_MY7 *headerItem;

@end

@implementation QX9_GCGiftWallViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// 初始化view
- (void)setupViews {
    [self.view addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    [self.view addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(NaviBar_H+1);
        make.bottom.mas_equalTo(0);

    }];
}

/// 数据绑定
- (void)bindData {
    self.headerItem = [QX9_GCGiftWallHeaderItem_MY7 new];
    self.headerItem.avatarUrl = [self.avatarUrl gc_imageUrlWithQuality:40];
    self.headerItem.name = self.nickName;
    [self getRefreshData];
}

- (void)addRefreshFooter {
    @weakify(self);
    [self.collectionView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNextData];
    }];
}

/// 获取网络数据
- (void)getRefreshData {
    @weakify(self);
    [[[self.api makeDataClass:GCGiftWallListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.giftItemList removeAllObjects];
        GCGiftWallListModel *resData = (GCGiftWallListModel *)response.data;
        [self.collectionView refreshSuccessWithHasNextPage:resData.hasNext];
        self.collectionView.nextPosition = resData.nextPos;
        self.headerItem.countStr = @(resData.total).stringValue;
        NSArray *items = [self transformDataFromModels:resData.gifts];
        [self.giftItemList addObjectsFromArray:items];
        if (resData.hasNext) {
            [self addRefreshFooter];
        }
        [self.collectionView reloadData];
    }] getGiftWallWithUseId:self.userId pos:self.collectionView.nextPosition size:40];
}

/// 获取下一页数据
- (void)getNextData {
    @weakify(self);
    [[[[self.api makeDataClass:GCGiftWallListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCGiftWallListModel *resData = (GCGiftWallListModel *)response.data;
        [self.collectionView refreshSuccessWithHasNextPage:resData.hasNext];
        self.collectionView.nextPosition = resData.nextPos;
        self.headerItem.countStr = @(resData.total).stringValue;
        NSArray *items = [self transformDataFromModels:resData.gifts];
        [self.giftItemList addObjectsFromArray:items];
        [self.collectionView reloadData];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.collectionView refreshFailure];
    }] getGiftWallWithUseId:self.userId pos:self.collectionView.nextPosition size:40];
}

/// 数据转换
- (NSArray<QX9_GCGiftWallCellItem_MY7 *> *)transformDataFromModels:(NSArray<GCGiftWallGiftModel *> *)models {
    NSMutableArray *items = [NSMutableArray array];
    [models enumerateObjectsUsingBlock:^(GCGiftWallGiftModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:obj.giftId];
        QX9_GCGiftWallCellItem_MY7 *item = [QX9_GCGiftWallCellItem_MY7 new];
        item.iconUrl = giftModel.staticSrc;
        item.name = giftModel.name;
        item.countStr =  [NSString stringWithFormat:@"%lld", obj.count];
        WeakSelf(self);
        @weakify(item);
        item.clickHanlder = ^{
            @strongify(item);
            GCGiftAlertViewModel *viewModel = [[GCGiftAlertViewModel alloc] init];
            viewModel.iconUrl = item.iconUrl;
            viewModel.giftName = item.name;
            viewModel.uintCoinCount = giftModel.coin;
            viewModel.intimacyProportion = giftModel.intimacyProportion;
            viewModel.count = 1;
            viewModel.sendType = GCGiftAlertViewSendType_FollowSend;
            
            MWAlerter *alert = [MWAlerter alertGiftViewWithViewModel:viewModel];
            @weakify(alert);
            @weakify(viewModel);
            viewModel.didClickEnsureHandler = ^{
                @strongify(alert);
                @strongify(viewModel);
                [alert hide];
                [weakself sendGiftWithModel:giftModel count:viewModel.count];
            };
            viewModel.closeClickHanlder = ^{
                @strongify(alert);
                [alert hide];
            };
        };
        [items addObject:item];
    }];
    return [items copy];
}

/// 送礼物请求
- (void)sendGiftWithModel:(GCGiftModel *)giftModel count:(NSUInteger)count {
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:(int32_t)count conversationId:self.userId conversationType:GCConversationTypeChat userIds:@[@(self.userId)]];

    @weakify(self);
    [[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.showMsg([NSString stringWithFormat:@"成功送出%lu个%@", count, giftModel.name]);
        [self getRefreshData];
    }] sendGiftWithReqModel:reqModel];
}

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.giftItemList.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCGiftWallCellItem_MY7 *item = [self.giftItemList objectAtIndex:indexPath.row];
    if (!item) {
        return UICollectionViewCell.new;
    }
    QX9_GCGiftWallCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_GCGiftWallCell_MY7.class) forIndexPath:indexPath];
    [cell reloadWithItem:item];
    return cell;
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 0 && [kind isEqualToString:UICollectionElementKindSectionHeader]) {
        QX9_GCGiftWallHeaderView_MY7 *headerView = [collectionView dequeueReusableSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:NSStringFromClass(QX9_GCGiftWallHeaderView_MY7.class) forIndexPath:indexPath];
        [headerView reloadWithItem:self.headerItem];
        return headerView;
    }
    return nil;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0,0,50,0);
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 10;
        layout.minimumInteritemSpacing = 9;
        layout.headerReferenceSize = CGSizeMake(Screen_W-32, 176);
        CGFloat width = (Screen_W - 16 * 2 - 9 * 3) / 4;
        CGFloat height = width * 103 / 79;
        layout.itemSize = CGSizeMake(width, height);
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, Screen_W-32, Screen_H) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.hidesFooterWhenNoMoreData = YES;
        [_collectionView registerClass:[QX9_GCGiftWallCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCGiftWallCell_MY7 class])];
        [_collectionView registerClass:QX9_GCGiftWallHeaderView_MY7.class forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:NSStringFromClass(QX9_GCGiftWallHeaderView_MY7.class)];
    }
    return _collectionView;
}

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCGiftModuleService imageNamed:@"gift_bg_giftwall"];
    }
    return _bgView;
}

- (NSMutableArray<QX9_GCGiftWallCellItem_MY7 *> *)giftItemList {
    if (!_giftItemList) {
        _giftItemList = [NSMutableArray array];
    }
    return _giftItemList;
}

@end
