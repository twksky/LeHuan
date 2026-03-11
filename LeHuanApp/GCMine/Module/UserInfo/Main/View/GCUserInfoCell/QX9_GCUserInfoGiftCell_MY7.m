//
//  GCUserInfoGiftCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoGiftCell_MY7.h"
#import "GCPublic.h"

 

@interface GCUserInfoGiftItemCell : UICollectionViewCell


/// 设置数据
/// @param title 名称
/// @param num 数量
/// @param iconUrl 图片地址
- (void)setTitle:(NSString *)title num:(int)num iconUrl:(NSString *)iconUrl;


/// cell size
+ (CGSize)cellSize;
@end

@interface GCUserInfoGiftItemCell ()

@property (nonatomic, strong) UIView * bgV;
@property (nonatomic, strong) UILabel * desLab;
@property (nonatomic, strong) UILabel * numLab;
@property (nonatomic, strong) UIImageView * giftImgV;

@end

@implementation GCUserInfoGiftItemCell

- (void)setTitle:(NSString *)title num:(int)num iconUrl:(NSString *)iconUrl {
    self.desLab.text = title;
    self.numLab.text =  [NSString stringWithFormat:@"×%d",num];

    [self.giftImgV sd_setImageWithURL:[NSURL URLWithString:[iconUrl gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];

}

+ (CGSize)cellSize  {
    CGFloat numOfLine = 4;
    CGFloat contanerW = Screen_W- 16*2;
    CGFloat itemW = ceilf((CGFloat)(contanerW - 16*2 - 6*(numOfLine - 1))/numOfLine) - 1;
    CGFloat itemH = itemW*(113.0/79);
    return CGSizeMake(itemW, itemH);
}


- (instancetype)initWithFrame:(CGRect)frame {
    
    if (self = [super initWithFrame:frame]) {
        
        [self setupView];
    }
    return self;
}

// 视图加载
- (void)setupView {
    
   
    
    [self.contentView addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.bottom.right.equalTo(self.contentView);
        make.height.equalTo(self.bgV.mas_width).multipliedBy(1.06);
    }];
    
    
    self.bgV.layer.cornerRadius = 8;
    self.bgV.clipsToBounds = YES;
    [self.contentView layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(25, 25)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    
    
    [self.contentView addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(6);
        make.right.offset(-6);
        make.bottom.offset(-22);
    }];
    
    [self.contentView addSubview:self.numLab];
    [self.numLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(6);
        make.right.offset(-6);
        make.bottom.offset(-6);
    }];
    
    [self.contentView addSubview:self.giftImgV];
    [self.giftImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.equalTo(self.bgV.mas_width).offset(-12);
        make.top.offset(0);
        make.centerX.offset(0);
    }];
}

#pragma mark - # Event Response



#pragma mark - # Getter
- (UIView *)bgV {
    if (!_bgV) {
        _bgV = [[UIView alloc] init];
        _bgV.backgroundColor = GCColor_Background;
    }
    return _bgV;
}


- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text1;
        _desLab.font = Fnt(11);
        _desLab.textAlignment = NSTextAlignmentCenter;
    }
    return _desLab;
}


- (UILabel *)numLab {
    if (!_numLab) {
        _numLab = [[UILabel alloc] init];
        _numLab.textColor = GCColor_Text1;
        _numLab.font = Fnt(11);
        _numLab.textAlignment = NSTextAlignmentCenter;
    }
    return _numLab;
}

- (UIImageView *)giftImgV {
    if (!_giftImgV) {
        _giftImgV = [[UIImageView alloc] init];
        _giftImgV.contentMode = UIViewContentModeScaleAspectFit;
        _giftImgV.layer.cornerRadius = 5;
        _giftImgV.clipsToBounds = YES;
    }
    return _giftImgV;
}

@end

#pragma mark- >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

@interface QX9_GCUserInfoGiftCell_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

/// 礼物
@property (nonatomic, strong) UICollectionView * collectionV;

/// 礼物数据
@property (nonatomic, strong) NSMutableArray <QX9_GCUserGiftCellItem_MY7 *> * giftArr;

@end

@implementation QX9_GCUserInfoGiftCell_MY7

/// 设置数据
/// @param giftArr 数据
- (void)setCellData:(NSArray <QX9_GCUserGiftCellItem_MY7 *> *)giftArr title:(NSString *)title {
    self.titleLab.text = title;
    
    [self.giftArr removeAllObjects];
    self.giftArr = [NSMutableArray arrayWithArray:giftArr];
    
    int numOfLine = (int)(self.giftArr.count/4 + ((self.giftArr.count%4)?1:0));
    CGFloat itemH = [GCUserInfoGiftItemCell cellSize].height;
    
    CGFloat collectionVH = (numOfLine* itemH) + 6*(numOfLine - 1);
    [self.collectionV mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(collectionVH);
    }];
    [self.collectionV reloadData];
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    
    UIView *cornerView = self.cornerView;
    [cornerView addSubview:self.collectionV];
    
    CGFloat containerW = Screen_W -16*2;
    
    [self.collectionV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(cornerView.mas_top).offset(12);
        make.left.offset(0);
        make.width.mas_equalTo(containerW);
        make.bottom.offset(-20);
    }];
}

#pragma mark- CollectionView DataSource
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    return self.giftArr.count;
    
}
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    
    GCUserInfoGiftItemCell * cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCUserInfoGiftItemCell" forIndexPath:indexPath];
    
    QX9_GCUserGiftCellItem_MY7 * item = self.giftArr[indexPath.row];
    [cell setTitle:item.name num:(int)item.num iconUrl:item.iconUrl];
    
    return cell;
}
#pragma mark- CollectionView Delegate
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCUserGiftCellItem_MY7 * item = self.giftArr[indexPath.row];
    !self.itemClickBlk?:self.itemClickBlk(item);
}

#pragma mark- Getting

- (UICollectionView *)collectionV {
    if (!_collectionV) {
        
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = 4;
        
        layout.itemSize = [GCUserInfoGiftItemCell cellSize];
        layout.sectionInset = UIEdgeInsetsMake(0, 16, 0, 16);
        _collectionV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        //     _collectionV.contentInset = UIEdgeInsetsMake(0,BLScaleWidth(36), 0, 0);
        _collectionV.showsHorizontalScrollIndicator = NO;
        _collectionV.showsVerticalScrollIndicator = NO;
        _collectionV.delegate = self;
        _collectionV.dataSource = self;
        _collectionV.backgroundColor = [UIColor whiteColor];
        
        
        [_collectionV registerClass:[GCUserInfoGiftItemCell class] forCellWithReuseIdentifier:NSStringFromClass([GCUserInfoGiftItemCell class])];
//        _collectionV.scrollEnabled = NO;
    }
    return _collectionV;
}


- (NSMutableArray *)giftArr {
    if (!_giftArr) {
        _giftArr = [[NSMutableArray alloc] init];
    }
    return _giftArr;
}

@end
