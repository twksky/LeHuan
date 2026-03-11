//
//  GCAudioRoomPaipaiMicView.m
//  GCRoom
//
//  Created by xqh on 2022/6/20.
//

#import "QX9_GCAudioRoomPaipaiMicView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCAudioRoomPaipaiMicCell_MY7.h"


@interface QX9_GCAudioRoomPaipaiMicView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** CollectionView */
@property (nonatomic, strong) UICollectionView            *collectionView;

@property (nonatomic, strong) GCAudioRoomViewModel *data;

@end

@implementation QX9_GCAudioRoomPaipaiMicView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self addSubview:self.collectionView];
        [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}


#pragma mark - Getter
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        CGFloat item_W = (int)((Screen_W - GCScaleFloat(20))/8.0);
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 0;
        layout.itemSize = CGSizeMake(item_W, 56);
        layout.sectionInset = UIEdgeInsetsMake(0, GCScaleFloat(10), 0, GCScaleFloat(10));
        _collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:layout];
        [_collectionView registerClass:QX9_GCAudioRoomPaipaiMicCell_MY7.class forCellWithReuseIdentifier:@"GCAudioRoomPaipaiMicCell"];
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
    QX9_GCAudioRoomPaipaiMicCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCAudioRoomPaipaiMicCell" forIndexPath:indexPath];
    if (self.data.memberMics.count > indexPath.item) {
        [cell attachData:self.data.memberMics[indexPath.item] atIndexPath:indexPath];
    } else {
        [cell attachData:nil atIndexPath:indexPath];
    }
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(paipaiMicView:didSelectedItemOnMic:)]) {
        [self.delegate paipaiMicView:self didSelectedItemOnMic:self.data.memberMics[indexPath.item]];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    self.data = data;
    [self.collectionView reloadData];
}

@end
