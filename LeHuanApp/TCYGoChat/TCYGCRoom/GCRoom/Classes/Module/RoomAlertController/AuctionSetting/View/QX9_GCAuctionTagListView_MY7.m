//
//  GCAuctionTagListView.m
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//

#import "QX9_GCAuctionTagListView_MY7.h"
#import "QX9_GCAuctionTagCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAuctionTagListView_MY7()<UICollectionViewDelegate, UICollectionViewDataSource>
@property (nonatomic, strong) UICollectionView *collectionView;
@end

@implementation QX9_GCAuctionTagListView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.collectionView];
        [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}

/// 刷新数据
- (void)reloadWithDataSource:(NSMutableArray<QX9_GCAuctionTagCellItem_MY7 *> *)dataSource {
    _dataSource = dataSource;
    [self.collectionView reloadData];
}

/// 刷新
- (void)reload {
    [self.collectionView reloadData];
}

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCAuctionTagCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
    if (!item) {
        return UICollectionViewCell.new;
    }
    QX9_GCAuctionTagCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_GCAuctionTagCell_MY7.class) forIndexPath:indexPath];
    [cell reloadCellWithItem:item];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return;
    }
    [self.dataSource enumerateObjectsUsingBlock:^(QX9_GCAuctionTagCellItem_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (idx == indexPath.row) {
            obj.isSelected = YES;
            !obj.didSelectHandler ?: obj.didSelectHandler(obj);
        } else {
            obj.isSelected = NO;
        }
    }];
}

- (CGSize)collectionView:(UICollectionView*)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath*)indexPath {
    QX9_GCAuctionTagCellItem_MY7 *item = [self.dataSource objectAtIndex:indexPath.row];
    return item.cellSize;
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumInteritemSpacing = 6;
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, Screen_W-20, 32) collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
        [_collectionView registerClass:[QX9_GCAuctionTagCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCAuctionTagCell_MY7 class])];
    }
    return _collectionView;
}

@end
