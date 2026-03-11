//
//  GCAudioRoomListOnMicUserView.m
//  AFBrowser
//
//  Created by pst on 2022/4/25.
//

#import "QX9_GCAudioRoomListOnMicUserView_MY7.h"
#import "QX9_GCAudioRoomListOnMicUserCollectionViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCAudioRoomListOnMicUserView_MY7()<UICollectionViewDelegate, UICollectionViewDataSource>
/** CollectionView */
@property (nonatomic, strong) UICollectionView   *collectionView;
@end

@implementation QX9_GCAudioRoomListOnMicUserView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data

-(void)setUserUrlArr:(NSArray *)userUrlArr{
    _userUrlArr = userUrlArr;
    [self.collectionView reloadData];
}

#pragma mark - UI

-(void)configSubview{
    // 列表
    [self addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}

#pragma mark - lazy
/// collectionView
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 3;
        layout.itemSize = CGSizeMake(16, 16);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        [_collectionView registerClass:QX9_GCAudioRoomListOnMicUserCollectionViewCell_MY7.class forCellWithReuseIdentifier:@"GCAudioRoomListOnMicUserCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = UIColor.whiteColor;
        _collectionView.showsHorizontalScrollIndicator = NO;
//        _collectionView.contentInset = UIEdgeInsetsMake(0,0, 0, 0);
    }
    return _collectionView;
}

#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.userUrlArr.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCAudioRoomListOnMicUserCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCAudioRoomListOnMicUserCollectionViewCell" forIndexPath:indexPath];
    cell.userUrl = self.userUrlArr[indexPath.row];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
}

@end
