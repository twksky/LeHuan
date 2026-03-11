//
//  QX9_GCAlbumUserResultTableViewCell_MY7.m
//  GCHome
//
//  Created by Apple on 2024/4/22.
//

#import "QX9_GCAlbumUserResultTableViewCell_MY7.h"
#import "GCPublic.h"

@interface QX9_GCAlbumUserResultTableViewCell_MY7()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>
/// 相册
@property (nonatomic, strong) UICollectionView * collectionV;
@end

@implementation QX9_GCAlbumUserResultTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews
{
    CGFloat bgHeight = [QX9_GCAlbumUserResultTableViewCell_MY7 bgHeight];
    self.bgView.frame = CGRectMake(0, 0, Screen_W , bgHeight);
    
   // self.bgView.layer.cornerRadius = 12;
    
    /*
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:self.bgView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(36, 36)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = self.bgView.bounds;
    maskLayer.path = maskPath.CGPath;
    self.bgView.layer.mask = maskLayer;*/
    
    [super configSubviews];
    
    [self.bgView addSubview:self.headerImg];
    [self.bgView addSubview:self.dressUpImgView];
    CGFloat imgOffsetX = 6;
    CGFloat imgH = [QX9_GCAlbumUserResultTableViewCell_MY7 imgHeight];
    CGFloat imgW = [QX9_GCAlbumUserResultTableViewCell_MY7 normalImgH];
    CGFloat imgTopY = [QX9_GCAlbumUserResultTableViewCell_MY7 imgTopY];
    
    [self.headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgView.mas_top).offset(imgTopY);
        make.left.equalTo(self.bgView.mas_left).offset(imgOffsetX);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgW));
    }];
    
    [self.dressUpImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.headerImg.mas_centerX);
        make.centerY.equalTo(self.headerImg.mas_centerY);
        make.width.height.equalTo(@(imgH+20));
    }];
    
    [self.bgView addSubview:self.playerView];
    
    // 播放器
    [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.headerImg);
    }];
    self.playerView.layer.cornerRadius = 6.0f;
    
    
    // 新人标识
    /*
    [self.bgView addSubview:self.ntypeBtn];
    [self.ntypeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerImg);
        make.top.equalTo(self.headerImg.mas_top).offset(5);
        make.height.mas_equalTo(12);
        make.width.mas_equalTo(25);
    }];*/
    
    // 在线状态
    [self.bgView addSubview:self.onlineImg];
    [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.headerImg.mas_bottom);
        make.right.equalTo(self.headerImg.mas_right);
        make.height.width.equalTo(@(12));
    }];
    
    // 相册
    [self.bgView addSubview:self.collectionV];
    CGFloat ablumH = [QX9_GCAlbumUserResultTableViewCell_MY7 ablumH];
    [self.collectionV mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.bottom.equalTo(self.headerImg.mas_bottom);
        make.bottom.equalTo(self.headerImg.mas_bottom);
        make.left.equalTo(self.headerImg.mas_right).offset(5);
        make.height.equalTo(@(ablumH));
        make.right.equalTo(self.bgView.mas_right);
    }];
    
    
   // [self.bgView bringSubviewToFront:self.greetView];
    
    
    [self.contentView addSubview:self.bottomLine];
    [self.bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView.mas_left).offset(imgOffsetX+5+imgH);
        make.height.equalTo(@(.5));
        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.bottom.offset(0);
    }];
}


-(void)updateWithModel:(GCHomeListItemModel *)model
{
   
    
    if(self.item != model){
        [self.collectionV reloadData];
    }
    
    [super updateWithModel:model];

    //self.videoItem.
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
    
    
    if(self.item.videoLink.length>0){
        self.headerImg.hidden = YES;
        self.playerView.hidden = NO;
        //[self.playerView playVideoItem:self.videoItem completion:nil];
        //[GoChat.downloadService preloadingVideo:self.item.videoLink];
        [self.playerView prepareVideoItem:self.videoItem active:NO];
        
    }else{
        self.headerImg.hidden = NO;
        self.playerView.hidden = YES;
    }
    
    
}




#pragma mark- Getting
 
- (UICollectionView *)collectionV {
    if (!_collectionV) {
        //__weak typeof(self) weakSelf = self;
        CGFloat ablumH = [QX9_GCAlbumUserResultTableViewCell_MY7 ablumH];
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 5;
        layout.minimumInteritemSpacing = 5;
        layout.itemSize = CGSizeMake(ablumH, ablumH);
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _collectionV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        //     _collectionV.contentInset = UIEdgeInsetsMake(0,BLScaleWidth(36), 0, 0);
        _collectionV.showsHorizontalScrollIndicator = NO;
        _collectionV.showsVerticalScrollIndicator = NO;
        _collectionV.scrollEnabled = NO;
        _collectionV.delegate = self;
        _collectionV.dataSource = self;
        _collectionV.backgroundColor = [UIColor whiteColor];
        [_collectionV registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:@"HomeUserInfoPhotoCell"];
        _collectionV.userInteractionEnabled = NO;
        
    }
    return _collectionV;
}






#pragma mark- CollectionView DataSource
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    if (self.item.pictures.count >3) {
        return 3;
    }
    return self.item.pictures.count;
}
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    UICollectionViewCell * cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"HomeUserInfoPhotoCell" forIndexPath:indexPath];
    if (cell && ![cell.contentView viewWithTag:11]) {
        UIImageView * imgV = [UIImageView new];
        imgV.backgroundColor = GCColor_Background;
        imgV.contentMode = UIViewContentModeScaleAspectFill;
        imgV.userInteractionEnabled = YES;
        //CGFloat ablumH = [QX9_GCAlbumUserResultTableViewCell_MY7 ablumH];
        imgV.layer.cornerRadius = 6.0f;
        imgV.clipsToBounds = YES;
        imgV.tag = 11;
        [cell.contentView addSubview:imgV];
        [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(cell.contentView);
        }];
    }
    
    UIImageView * imgV = [cell.contentView viewWithTag:11];
    //imgV.backgroundColor = UIColor.redColor;
    
    [imgV sd_setImageWithURL:[NSURL URLWithString:[self.item.pictures[indexPath.row] gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];
    
    
    return cell;
}

#pragma mark - 尺寸

+ (CGFloat)ablumH
{
    return 30;
}

+ (CGFloat)imgHeight
{
    CGFloat normalH = [self  normalImgH];
    
    CGFloat height = normalH + 0;
    return height;
}

+ (CGFloat)bgHeight
{
    CGFloat imgTopY = [self imgTopY];
    CGFloat normalImgH = [self imgHeight];
    CGFloat height = imgTopY*2 +normalImgH;
    return height;
}

+ (CGFloat)cellHeight
{
    CGFloat bgHeight = [self bgHeight];
    return bgHeight + 10;
}

@end
