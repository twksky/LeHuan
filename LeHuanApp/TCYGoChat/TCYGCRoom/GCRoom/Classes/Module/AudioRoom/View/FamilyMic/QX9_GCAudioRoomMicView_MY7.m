//
//  GCAudioRoomMicView.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "QX9_GCAudioRoomMicView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCAudioRoomMicCollectionViewCell_MY7.h"


@interface QX9_GCAudioRoomMicView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** CollectionView */
@property (nonatomic, strong) UICollectionView            *collectionView;

/** 数据 */
@property (nonatomic, strong) GCAudioRoomViewModel        *data;

@end


@implementation QX9_GCAudioRoomMicView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self addSubview:self.collectionView];
    }
    return self;
}


#pragma mark - Getter
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        CGFloat item_W = (int)((Screen_W-GCScaleFloat(15))/4);
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 0;
        layout.itemSize = CGSizeMake(item_W, 110);
        layout.sectionInset = UIEdgeInsetsMake(0, GCScaleFloat(7.5), 0, GCScaleFloat(7.5));
        _collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:layout];
        [_collectionView registerClass:QX9_GCAudioRoomMicCollectionViewCell_MY7.class forCellWithReuseIdentifier:@"GCAudioRoomMicCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = UIColor.clearColor;
        [self addSubview:_collectionView];
    }
    return _collectionView;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return 8;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCAudioRoomMicCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCAudioRoomMicCollectionViewCell" forIndexPath:indexPath];
    if (self.data.mics.count > indexPath.item) {
        [cell attachData:self.data.mics[indexPath.item] atIndexPath:indexPath];
    } else {
        [cell attachData:nil atIndexPath:indexPath];
    }
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(micView:didSelectedItemAtIndex:)]) { 
        [self.delegate micView:self didSelectedItemAtIndex:indexPath.item];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    self.data = data;
    [self.collectionView reloadData];
}


@end

