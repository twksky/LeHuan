//
//  GCGiftStoreListViewController.m
//  GCGift
//
//  Created by HuanZheng on 2022/1/25.
//

#import "QX9_GCGiftStoreListViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCGiftStoreListCell_MY7.h"
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/MWAlerter+GCExtension.h>
#import <GCPublic/GCGiftAlertViewModel.h>
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCGiftStoreListViewController_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource>
//礼物列表view
@property (nonatomic, strong) UICollectionView *collectionView;
@end

@implementation QX9_GCGiftStoreListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];

    [self setupViews];
    [self bindData];
}

//初始化布局
- (void)setupViews {
    self.view.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    [self.view addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.bottom.mas_equalTo(0);
    }];
}

//数据处理
- (void)bindData {
    if (self.dataSource.count == 0) {
        self.dataSource = [GCCommonDatabase getOnlineGiftListWithGroupType:self.groupId];
    }
    [self.collectionView reloadData];
}

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCGiftModel *item = [self.dataSource objectAtIndex:indexPath.row];
    if (!item) {
        return UICollectionViewCell.new;
    }
    QX9_GCGiftStoreListCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_GCGiftStoreListCell_MY7.class) forIndexPath:indexPath];
    [cell reloadWithIconUrl:item.staticSrc name:item.name coinCount:item.coin / 100 bagNum:0 shiti:(item.type==GCGiftTypeShiti)?YES:NO];
    return cell;
}

- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0,0,30,0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    GCGiftModel *item = [self.dataSource objectAtIndex:indexPath.row];
    GCGiftAlertViewModel *alertModel = [GCGiftAlertViewModel new];
    alertModel.iconUrl = item.staticSrc;
    alertModel.giftName = item.name;
    alertModel.uintCoinCount = item.coin;
    alertModel.count = 1;
    alertModel.intimacyProportion = item.intimacyProportion;
    MWAlerter *alert = [MWAlerter alertGiftViewWithViewModel:alertModel];
    @weakify(alert);
    __weak typeof(item) weakitem = item;
    __weak typeof(self) weakSelf = self;
    @weakify(alertModel);
    alertModel.didClickEnsureHandler = ^{
        @strongify(alert);
        @strongify(alertModel);
        if (weakSelf.didSelectSendGiftHandler) {
            weakSelf.didSelectSendGiftHandler(weakitem, alertModel.count);
        }
        [alert hide];
    };
    alertModel.closeClickHanlder = ^{
        @strongify(alert);
        [alert hide];
    };
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 9;
        layout.minimumInteritemSpacing = 9;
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
        [_collectionView registerClass:[QX9_GCGiftStoreListCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCGiftStoreListCell_MY7 class])];
    }
    return _collectionView;
}

@end
