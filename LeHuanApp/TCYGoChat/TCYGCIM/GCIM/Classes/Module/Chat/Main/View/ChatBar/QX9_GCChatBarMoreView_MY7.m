//
//  GCChatBarMoreView.m
//  GCIM
//
//  Created by alfie on 2022/3/23.
//

#import "QX9_GCChatBarMoreView_MY7.h"
#import <GCPublic/GCPublic.h>

#pragma mark - 🌺🌺 GCChatBarMoreCollectionViewCell
@interface GCChatBarMoreCollectionViewCell : UICollectionViewCell

/** 标题 */
@property (nonatomic, strong) UILabel            *titleLb;

/** 图片 */
@property (nonatomic, strong) UIImageView        *imgView;

@end

@implementation GCChatBarMoreCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
                
        _imgView = UIImageView.new;
        [self.contentView addSubview:_imgView];

        _titleLb = [UILabel new];
        _titleLb.font = GCFont_Regular(11);
        _titleLb.textColor = GCColor_Text3;
        _titleLb.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_titleLb];
        
        // 布局
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.top.offset(10);
            make.centerX.offset(0);
            make.width.height.offset(40);
        }];
        
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.offset(-10);
        }];
    }
    return self;
}

@end


#pragma mark - 🌺🌺 GCChatBarMoreView
@interface QX9_GCChatBarMoreView_MY7 () <UICollectionViewDelegate, UICollectionViewDataSource>

/** CollectionView */
@property (nonatomic, strong) UICollectionView   *collectionView;

/** 数据源 */
@property (nonatomic, strong) GCChatViewModel    *data;

@end


@implementation QX9_GCChatBarMoreView_MY7


#pragma mark - Getter
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [UICollectionViewFlowLayout new];
        CGFloat item_W;
        if (self.data.conversation.type == GCConversationTypeChat) {
            item_W = (int)(Screen_W/3);
        } else {
            item_W = (int)(Screen_W/4);
        }
        layout.minimumInteritemSpacing = 0;
        layout.minimumLineSpacing = 0;
        layout.itemSize = CGSizeMake(item_W, 80);
        layout.sectionInset = UIEdgeInsetsMake(0, 0, 0, 0);

        _collectionView = [[UICollectionView alloc] initWithFrame:self.bounds collectionViewLayout:layout];
        [_collectionView registerClass:GCChatBarMoreCollectionViewCell.class forCellWithReuseIdentifier:@"GCChatBarMoreCollectionViewCell"];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = GCColorFromString(@"#EEEDF0");
        [self addSubview:_collectionView];
    }
    return _collectionView;
}


#pragma mark -- UICollectionViewDelegate
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.data.chatBarModel.moreItems.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCChatBarMoreCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCChatBarMoreCollectionViewCell" forIndexPath:indexPath];
    GCChatBarMoreItem *item = self.data.chatBarModel.moreItems[indexPath.item];
    if (item.type == GCChatBarMoreItemTypeActivity) {
        cell.titleLb.text = item.activity.activityName;
        [cell.imgView sd_setImageWithURL:[NSURL URLWithString:item.activity.icon ?: @""] placeholderImage:PlaceholderImage_Default];
    } else {
        cell.titleLb.text = item.title;
        cell.imgView.image = item.image;
    }
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if ([self.delegate respondsToSelector:@selector(moreView:didSelectedItemAtIndex:)]) {
        [self.delegate moreView:self didSelectedItemAtIndex:indexPath.item];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(GCChatViewModel *)data {
    self.data = data;
    [self.collectionView reloadData];
}

@end

