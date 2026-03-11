//
//  GCShieldPhotoCell.m
//  GCMoment
//
//  Created by Yufei on 2022/1/29.
//

#import "QX9_GCShieldPhotoCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
 
#import <AFNetworking/UIButton+AFNetworking.h>
#import <GCPublic/GCUserModel.h>

#pragma mark- >>>>>>>>>>>>>>>>>>GCShieldPhotoCellItemCell

@interface GCShieldPhotoCellItemCell : UICollectionViewCell

/// 设置图片地址
/// @param imgUrl url
- (void)setImgUrl:(NSString *)imgUrl;

@end

@interface GCShieldPhotoCellItemCell ()

/// 图片按钮
@property (nonatomic, strong) UIImageView * imageV;

@end


@implementation GCShieldPhotoCellItemCell

/// 设置图片地址
/// @param imgUrl url
- (void)setImgUrl:(NSString *)imgUrl {

    [self.imageV sd_setImageWithURL:[NSURL URLWithString:[imgUrl gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];
}

- (instancetype)initWithFrame:(CGRect)frame {
    
    if (self = [super initWithFrame:frame]) {
        
        [self.contentView addSubview:self.imageV];
        [self.imageV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
        self.imageV.layer.cornerRadius = 6;
        self.imageV.clipsToBounds = YES;
        
    }
    return self;
}
#pragma mark - # Getter
- (UIImageView *)imageV {
   if (!_imageV) {
       _imageV = [[UIImageView alloc] init];
       _imageV.contentMode = UIViewContentModeScaleAspectFill;
   }
   return _imageV;
}

@end

#pragma mark- >>>>>>>>>>>>>>>>>>GCShieldPhotoCell
@interface QX9_GCShieldPhotoCell_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>



/// 内容
@property (nonatomic, strong) UILabel * contentLab;

/// 一张图片时
@property (nonatomic, strong) UIButton * oneImgBtn;

/// 图片展示
@property (nonatomic, strong) UICollectionView * collectionV;
    
/// 图片数组
@property (nonatomic, strong) NSArray <GCPhotoModel *> * imgArr;

@end


@implementation QX9_GCShieldPhotoCell_MY7

- (void)setCellData:(GCShieldMomentItem *)data {
    [super setCellData:data];
  
    self.contentLab.text = data.moment.text;
    
    self.imgArr = [NSArray arrayWithArray:data.moment.pictures];
    if (self.imgArr.count == 1) {
        self.oneImgBtn.hidden = NO;
        self.collectionV.hidden = YES;
        
        [self.oneImgBtn setImageForState:UIControlStateNormal withURL:[NSURL URLWithString:[self.imgArr[0].src gc_imageUrlWithQuality:60]]];
        
        CGSize oneImgSize = [self.class photoContentSizeWithItem:self.imgArr[0]];
        //只有一张图片时
        [self.oneImgBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLab);
            make.top.equalTo(self.contentLab.mas_bottom).offset(10);
            make.width.mas_equalTo(oneImgSize.width);
            make.height.mas_equalTo(oneImgSize.height);
        }];
        
        
        [self.cancelBlockBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.oneImgBtn.mas_bottom).offset(10);
            make.right.offset(-16);
            make.bottom.offset(-16);
            make.height.mas_equalTo(26);
        }];
        
    } else {
        
        self.oneImgBtn.hidden = YES;
        self.collectionV.hidden = NO;
        
        //更新collectionView大小
        [self.collectionV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nameLab);
            make.width.mas_equalTo([self collectionVW]);
            make.top.equalTo(self.contentLab.mas_bottom).offset(10);
            make.height.mas_equalTo([self collectionVHWithItemNum:self.imgArr.count]);
        }];
        
        
        [self.cancelBlockBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.collectionV.mas_bottom).offset(10);
            make.right.offset(-16);
            make.bottom.offset(-16);
            make.height.mas_equalTo(26);
        }];
        
        [self.collectionV reloadData];
    }
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [super setupView];
    
    [self.contentView addSubview:self.contentLab];
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab);
        make.right.offset(-35);
        make.top.equalTo(self.nameLab.mas_bottom).offset(10);
    }];
    
    [self.contentView addSubview:self.collectionV];
    [self.collectionV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab);
        make.right.offset(-35);
        make.width.mas_equalTo([self collectionVW]);
        make.top.equalTo(self.contentLab.mas_bottom).offset(10);
    }];
    
    [self.contentView addSubview:self.oneImgBtn];
    [self.oneImgBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab);
        make.top.equalTo(self.contentLab.mas_bottom).offset(10);
    }];
    self.oneImgBtn.layer.cornerRadius = 6;
    self.oneImgBtn.clipsToBounds = YES;
    
    [self.contentView addSubview:self.cancelBlockBtn];
    [self.cancelBlockBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.collectionV.mas_bottom).offset(10);
        make.right.offset(-16);
        make.bottom.offset(-16);
        make.height.mas_equalTo(26);
    }];
    
}

#pragma mark- CollectionV 大小计算

/// 显示一行多少个
- (int)numOfLineInCollectionV {
    return 3;
}
/// item间隔
- (int)itemSpace {
    return 6;
}
/// collectionV宽度
- (CGFloat)collectionVW {
    return Screen_W - (16 + 40) - 6 - 35;
}
/// collectionV 单元宽度
- (CGFloat)collectItemW {
    int numOfLine = [self numOfLineInCollectionV]; //多少行
    CGFloat itemSpace = [self itemSpace];
    return floorf(([self collectionVW] - (numOfLine - 1)*itemSpace)/numOfLine);
}

/// collectionV 高度
/// @param num 图片数量
- (CGFloat)collectionVHWithItemNum:(NSUInteger)num {
    int lines = (int)num/[self numOfLineInCollectionV] + (num%[self numOfLineInCollectionV]?1:0);
    
    return ceilf(lines*[self collectItemW] + (lines - 1)*[self itemSpace]);
}

#pragma mark- CollectionViewDatasource & delegate
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.imgArr.count;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GCShieldPhotoCellItemCell * cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([GCShieldPhotoCellItemCell class]) forIndexPath:indexPath];
    
    [cell setImgUrl:self.imgArr[indexPath.row].src];

    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    !self.imgClickBlk?:self.imgClickBlk(indexPath.row,self.imgArr);
}



#pragma mark- Event

- (void)imgAction {
    !self.imgClickBlk?:self.imgClickBlk(0,self.imgArr);
}

#pragma mark- Getting
     
- (UILabel *)contentLab {
    if (!_contentLab) {
        _contentLab = [[UILabel alloc] init];
        _contentLab.textColor = GCColor_Text1;
        _contentLab.font = GCFont_Regular(14);
        _contentLab.numberOfLines = 0;
    }
    return _contentLab;
}
        
 
- (UICollectionView *)collectionV {
     if (!_collectionV) {
         
         UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
         layout.minimumInteritemSpacing = [self itemSpace];
         layout.minimumLineSpacing = [self itemSpace];
         layout.itemSize = CGSizeMake([self collectItemW], [self collectItemW]);
         layout.scrollDirection = UICollectionViewScrollDirectionVertical;
         _collectionV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
         _collectionV.showsHorizontalScrollIndicator = NO;
         _collectionV.showsVerticalScrollIndicator = NO;
         _collectionV.scrollEnabled = NO;
         _collectionV.delegate = self;
         _collectionV.dataSource = self;
         _collectionV.backgroundColor = [UIColor whiteColor];
           
             
         [_collectionV registerClass:[GCShieldPhotoCellItemCell class] forCellWithReuseIdentifier:NSStringFromClass([GCShieldPhotoCellItemCell class])];
    
     }
     return _collectionV;
}

- (UIButton *)oneImgBtn {
    if (!_oneImgBtn) {
        _oneImgBtn = [UIButton new];
        [_oneImgBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
        [_oneImgBtn addTarget:self action:@selector(imgAction)  forControlEvents:UIControlEventTouchUpInside];
    }
    return _oneImgBtn;
}
        

- (NSArray *)imgArr {
    if (!_imgArr) {
        _imgArr = [[NSArray alloc] init];
    }
    return _imgArr;
}

@end


