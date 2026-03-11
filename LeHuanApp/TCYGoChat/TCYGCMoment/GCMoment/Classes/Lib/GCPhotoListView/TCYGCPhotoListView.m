//
//  GCPhotoListView.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/21.
//

#import "TCYGCPhotoListView.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCPhotoListViewCell.h"

@interface TCYGCPhotoListView ()<UICollectionViewDelegate, UICollectionViewDataSource>
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, assign) BOOL isMovingCell;
@end

@implementation TCYGCPhotoListView

/// 初始化
- (instancetype)initWithFrame:(CGRect)frame config:(GCPhotoListLayoutConfiguration *)config {
    self = [super initWithFrame:frame];
    if (self) {
        self.config = config;
        [self addSubview:self.collectionView];
        [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        self.collectionView.layer.masksToBounds = NO;
        UILongPressGestureRecognizer *longGesture = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
        [self.collectionView addGestureRecognizer:longGesture];
    }
    return self;
}

/// 通过viewModel 刷新
- (void)reloadWithViewModel:(GCPhotoListViewModel *)viewModel {
    _viewModel = viewModel;
    [self.collectionView reloadData];
}

/// 长按手势
- (void)longPressAction:(UILongPressGestureRecognizer *)sender {
    if (!self.viewModel.enableEdit) {
        return;
    }
    switch (sender.state) {
        case UIGestureRecognizerStateBegan: {
            if (!self.isMovingCell) {
                self.isMovingCell = YES;
                NSIndexPath *selectedIndexPath = [self.collectionView indexPathForItemAtPoint:[sender locationInView:self.collectionView]];
                [self.collectionView beginInteractiveMovementForItemAtIndexPath:selectedIndexPath];
            }
            break;
        }
        case UIGestureRecognizerStateChanged: {
            NSIndexPath *targetIndexPath = [self.collectionView indexPathForItemAtPoint:[sender locationInView:self.collectionView]];
            GCPhotoListCellItem *item = self.viewModel.items[targetIndexPath.item];
            if (item.isAddType) {
                [self.collectionView cancelInteractiveMovement];
                return;
            }
            //移动cell
            [self.collectionView updateInteractiveMovementTargetPosition:[sender locationInView:self.collectionView]];
            break;
        }
        case UIGestureRecognizerStateEnded: {
            self.isMovingCell = NO;
            //结束移动
            [self.collectionView endInteractiveMovement];
            break;
        }
        default:
            [self.collectionView cancelInteractiveMovement];
            break;
    }
}

#pragma mark - GCMomentCellBrowserProtocol
- (UIView *)getPreViewingRelationViewWithIndex:(NSUInteger)index {
    GCPhotoListViewCell *cell = (GCPhotoListViewCell *)[self.collectionView cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell.imageView;
}

#pragma mark - UICollectionViewDelegate && UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.viewModel.items.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCPhotoListCellItem *item = [self.viewModel.items objectAtIndex:indexPath.row];
    if (!item) {
        return UICollectionViewCell.new;
    }
    GCPhotoListViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(GCPhotoListViewCell.class) forIndexPath:indexPath];
    [cell reloadCellWithItem:item];
    return cell;
}

- (BOOL)collectionView:(UICollectionView *)collectionView canMoveItemAtIndexPath:(NSIndexPath *)indexPath {
    if (!self.viewModel.enableEdit) {
        return NO;
    }
    GCPhotoListCellItem *item = self.viewModel.items[indexPath.item];
    if (item.isAddType) {
        return NO;
    }
    return YES;
}

- (void)collectionView:(UICollectionView *)collectionView moveItemAtIndexPath:(NSIndexPath *)sourceIndexPath toIndexPath:(NSIndexPath*)destinationIndexPath {
    GCPhotoListCellItem *item = self.viewModel.items[sourceIndexPath.item];
    [self.viewModel.items removeObjectAtIndex:sourceIndexPath.item];
    [self.viewModel.items insertObject:item atIndex:destinationIndexPath.item];
}

#pragma mark - Getter

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        GCPhotoListLayoutConfiguration *config = self.config;
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = config.vSpacing;
        layout.minimumInteritemSpacing = config.hSpacing;
        
        layout.itemSize = config.itemSize;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor whiteColor];
        [_collectionView registerClass:[GCPhotoListViewCell class] forCellWithReuseIdentifier:NSStringFromClass([GCPhotoListViewCell class])];
    }
    return _collectionView;
}

@end
