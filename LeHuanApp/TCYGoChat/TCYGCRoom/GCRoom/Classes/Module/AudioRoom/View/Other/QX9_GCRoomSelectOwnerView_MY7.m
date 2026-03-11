//
//  GCRoomSelectOwnerView.m
//  GCRoom
//
//  Created by alfie on 2022/4/21.
//

#import "QX9_GCRoomSelectOwnerView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCRoomMember_MY7.h"

#pragma mark - 🌺🌺 GCRoomSelectOwnerCollectionViewCell

@interface GCRoomSelectOwnerCollectionViewCell : UICollectionViewCell

/** 头像 */
@property (nonatomic, strong) UIImageView   *avatarView;

/** 昵称 */
@property (nonatomic, strong) UILabel       *nicknameLb;

/** 选中icon */
@property (nonatomic, strong) UIImageView   *selectedImgView;

@end

@implementation GCRoomSelectOwnerCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        // 头像
        _avatarView = UIImageView.new;
        [_avatarView roundCornerRadius:25 borderWidth:0 borderColor:nil];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_avatarView];

        // 昵称
        _nicknameLb = [UILabel new];
        _nicknameLb.font = GCFont_Regular(10);
        _nicknameLb.textColor = GCColor_Text3;
        _nicknameLb.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_nicknameLb];
        
        // 选中icon
        _selectedImgView = UIImageView.new;
        [self.contentView addSubview:_selectedImgView];

        // 布局
        [_avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.centerX.offset(0);
            make.width.height.offset(50);
        }];
        
        [_nicknameLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.offset(0);
        }];
        
        [_selectedImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.equalTo(self.avatarView);
        }];
    }
    return self;
}


#pragma mark - 选中状态
- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    NSLog(@"-------------------------- 选中：%d --------------------------", selected);
    self.selectedImgView.image = selected ? [GCModuleService imageNamed:@"icon_select_red_corner_16"] : nil;
    if (selected) {
        [_avatarView roundCornerRadius:25 borderWidth:2 borderColor:GCColor_Main];
        self.selectedImgView.image = [GCModuleService imageNamed:@"icon_select_red_corner_16"];
    } else {
        [_avatarView roundCornerRadius:25 borderWidth:0 borderColor:nil];
        self.selectedImgView.image = nil;
    }
}


#pragma mark - 绑定数据
- (void)attachData:(QX9_GCRoomMember_MY7 *)data atIndexPath:(NSIndexPath *)indexPath {
    GCUserModel *user = data.user;
    [self.avatarView sd_setImageWithURL:MWURL(user.avatar) placeholderImage:PlaceholderImage_UserAvatar];
    self.nicknameLb.text = user.nickname;
}

@end

#pragma mark - 🌺🌺 GCRoomSelectOwnerView

@interface QX9_GCRoomSelectOwnerView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** CollectionView */
@property (nonatomic, strong) UICollectionView   *collectionView;

/** 数据源 */
@property (nonatomic, strong) NSArray            *data;
@end


@implementation QX9_GCRoomSelectOwnerView_MY7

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
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.itemSize = CGSizeMake(78, 68);
        layout.sectionInset = UIEdgeInsetsMake(0, 24, 0, 0);
        _collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:layout];
        [_collectionView registerClass:GCRoomSelectOwnerCollectionViewCell.class forCellWithReuseIdentifier:@"GCRoomSelectOwnerCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.showsHorizontalScrollIndicator = NO;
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
    GCRoomSelectOwnerCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCRoomSelectOwnerCollectionViewCell" forIndexPath:indexPath];
    [cell attachData:self.data[indexPath.row] atIndexPath:indexPath];
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    self.selectedIndex = indexPath.item;
//    if ([self.delegate respondsToSelector:@selector(selectOwnerView:didSelectedItemAtIndex:)]) {
//        [self.delegate selectOwnerView:self didSelectedItemAtIndex:indexPath.item];
//    }
}


#pragma mark - 绑定数据
- (void)attachData:(NSArray *)data {
    self.data = data;
    [self.collectionView reloadData];
    [self.collectionView selectItemAtIndexPath:[NSIndexPath indexPathForRow:self.selectedIndex inSection:0] animated:NO scrollPosition:(UICollectionViewScrollPositionNone)];
}


@end

