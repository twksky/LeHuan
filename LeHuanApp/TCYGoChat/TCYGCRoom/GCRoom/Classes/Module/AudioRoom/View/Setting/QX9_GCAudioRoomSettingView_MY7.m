//
//  GCAudioRoomSettingView.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "QX9_GCAudioRoomSettingView_MY7.h"
#import <GCPublic/GCPublic.h>

#pragma mark - 🌺🌺 GCAudioRoomSettingCollectionViewCell
@interface GCAudioRoomSettingCollectionViewCell : UICollectionViewCell

/** 标题 */
@property (nonatomic, strong) UILabel            *titleLb;

/** 图片 */
@property (nonatomic, strong) UIImageView        *imgView;

@end

@implementation GCAudioRoomSettingCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {

        _imgView = UIImageView.new;
        [self.contentView addSubview:_imgView];

        _titleLb = [UILabel new];
        _titleLb.font = GCFont_Regular(11);
        _titleLb.textColor = GCColor_Text4;
        _titleLb.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_titleLb];

        // 布局
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {

            make.top.offset(12.5);
            make.centerX.offset(0);
            make.width.height.offset(40);
        }];

        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.offset(-12.5);
        }];
    }
    return self;
}

@end


#pragma mark - 🌺🌺 GCAudioRoomSettingView
@interface QX9_GCAudioRoomSettingView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** 标题 */
@property (nonatomic, strong) UILabel            *titleLb;

/** CollectionView */
@property (nonatomic, strong) UICollectionView   *collectionView;

/** 数据源 */
@property (nonatomic, strong) NSArray <QX9_GCRoomSettingItemModel_MY7 *> *data;

@end


@implementation QX9_GCAudioRoomSettingView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = UIColor.whiteColor;
    }
    return self;
}


#pragma mark - Getter
/// 标题
- (UILabel *)titleLb {
    if (!_titleLb) {
        _titleLb = [[UILabel.new makeFont:GCFont_Regular(11)] makeTextColor:GCColor_Text4];
        [self addSubview:_titleLb];
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(20);
            make.top.offset(16);
        }];
    }
    return _titleLb;
}

/// collectionView
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        CGFloat item_W = (int)(Screen_W/4);
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 0;
        layout.itemSize = CGSizeMake(item_W, 80);
        layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);

        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 48, Screen_W, 160) collectionViewLayout:layout];
        [_collectionView registerClass:GCAudioRoomSettingCollectionViewCell.class forCellWithReuseIdentifier:@"GCAudioRoomSettingCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = UIColor.whiteColor;
        [self addSubview:_collectionView];
    }
    return _collectionView;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.data.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCAudioRoomSettingCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCAudioRoomSettingCollectionViewCell" forIndexPath:indexPath];
    QX9_GCRoomSettingItemModel_MY7 *item = self.data[indexPath.item];
    cell.titleLb.text = item.title;
    cell.imgView.image = item.image;
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(roomSettingView:didSelectedItem:)]) {
        [self.delegate roomSettingView:self didSelectedItem:self.data[indexPath.item]];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(NSArray *)data mode:(GCRoomMode)mode {
    self.titleLb.text = mode == GCRoomModeFamily ? @"房间设置" : @"设置";
    self.data = data;
    [self.collectionView reloadData];
}

@end

