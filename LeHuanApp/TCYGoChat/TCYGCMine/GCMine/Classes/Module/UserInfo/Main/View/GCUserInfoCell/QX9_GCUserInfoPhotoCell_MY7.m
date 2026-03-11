//
//  GCUserInfoPhotoCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/17.
//

#import "QX9_GCUserInfoPhotoCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import "QX9_GCAlbumPhotoModel_MY7.h"
 


@interface QX9_GCUserInfoPhotoCell_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>


/// 相片
@property (nonatomic, strong) UICollectionView * collectionV;
@property (nonatomic, strong) id  data;

/// 图片数组
@property (nonatomic, strong) NSMutableArray * imgArr;
/// 图片原数据数组
@property (nonatomic, strong) NSArray * imgItemArrs;
/// 展示类型枚举
@property (nonatomic, assign) GCUserInfoPhotoCellType type;


/// footer
@property (nonatomic, strong) SideRefreshFooter * refreshFooter;

@end


@implementation QX9_GCUserInfoPhotoCell_MY7

- (void)setCellData:(NSArray *)imgItemArrs imgKey:(NSString *)imgKey total:(int64_t)total title:(NSString *)title {
    
    
    self.imgArr = [imgItemArrs valueForKeyPath:imgKey];
    self.imgItemArrs = imgItemArrs;
    self.titleLab.text =  [NSString stringWithFormat:@"%@%@",title,(total > 0)? [NSString stringWithFormat:@"(%lld)",total]:@""];
    
    [self.collectionV reloadData];
}

- (void)hiddenFooterView
{
    _collectionV.sideRefreshFooter = nil;
}

- (void)prepareForReuse {
    [super prepareForReuse];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier withType:(GCUserInfoPhotoCellType)type {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.type = type;
        //view
        [self setupView];
    }
    return self;
}


/// 布局
- (void)setupView {
  
    
    [self.contentView addSubview:self.collectionV];
    [self.collectionV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.titleLab.mas_bottom).offset(12);
        make.height.mas_equalTo(60);
        make.bottom.offset(-30);
    }];
}

- (UIView *)getBrowerIndexView:(NSInteger)index
{
    NSIndexPath *indexPath = [NSIndexPath indexPathForItem:index inSection:0];
    
    UICollectionViewCell *cell =  [self.collectionV cellForItemAtIndexPath:indexPath];
    
    UIImageView *imgV = (UIImageView *)[cell viewWithTag:11];
    
    return imgV;
}

#pragma mark- CollectionView DataSource
- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
    return 1;
}
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (self.type == GCUserInfoPhotoCellTypeMineDynamic) {
        return self.imgArr.count + 1;
    }
    if (self.type == GCUserInfoPhotoCellTypeMineAlbum) {
        return self.imgArr.count + 1;
    }
    else if (self.type == GCUserInfoPhotoCellTypeMineDynamic) {
        return self.imgArr.count;
    } else {
        return self.imgArr.count;
    }

}
- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    UICollectionViewCell * cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCUserInfoPhotoCell" forIndexPath:indexPath];
    if (cell) {
        
        if (![cell.contentView viewWithTag:11]) {
            UIImageView * imgV = [UIImageView new];
            imgV.backgroundColor = GCColor_Background;
            imgV.contentMode = UIViewContentModeScaleAspectFill;
            imgV.userInteractionEnabled = YES;
            imgV.layer.cornerRadius = 6;
            imgV.clipsToBounds = YES;
            imgV.tag = 11;
            [cell.contentView addSubview:imgV];
            [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(cell.contentView);
            }];
        }
        if (![cell.contentView viewWithTag:12]) {
            UILabel *_statusLb = [[UILabel alloc] initWithFrame:CGRectMake(cell.contentView.width - 42, 0, 42, 16)];
            _statusLb.text = @"审核中";
            _statusLb.textColor = GCColor_White;
            _statusLb.backgroundColor = GCColor_Main;
            _statusLb.textAlignment = NSTextAlignmentCenter;
            _statusLb.font = GCFont_Regular(10);
            [_statusLb roundCornerRadius:@[@0,@8,@0,@8]];
            _statusLb.hidden = YES;
            _statusLb.tag = 12;
            [cell.contentView addSubview:_statusLb];
        }
        if (![cell.contentView viewWithTag:13]) {
            UILabel *_failLb = [[UILabel alloc] initWithFrame:cell.contentView.bounds];
            _failLb.text = @"未通过";
            _failLb.textColor = GCColor_White;
            _failLb.backgroundColor = [UIColor colorWithHexString:@"000000" alpha:0.6];
            _failLb.textAlignment = NSTextAlignmentCenter;
            _failLb.font = GCFont_Regular(11);
            _failLb.hidden = YES;
    //        _failLb.userInteractionEnabled = NO;
            _failLb.tag = 13;
            _failLb.layer.cornerRadius = 6;
            _failLb.clipsToBounds = YES;
            [cell.contentView addSubview:_failLb];
        }
    }
    
    UIImageView * imgV = [cell.contentView viewWithTag:11];
    UILabel *_statusLb = [cell.contentView viewWithTag:12];
    UILabel *_failLb   = [cell.contentView viewWithTag:13];
    _statusLb.hidden   = YES;
    _failLb .hidden    = YES;
    imgV.image = nil;
    if (self.type == GCUserInfoPhotoCellTypeMineDynamic || self.type == GCUserInfoPhotoCellTypeMineAlbum) {
        //我的，多了个添加按钮
        if (indexPath.row == 0) {
            //增加按钮
            [imgV sd_setImageWithURL:nil placeholderImage:nil];
            imgV.image = [GCMineModuleService imageNamed:@"userInfoAdd"];
            

        } else {
     
            [imgV sd_setImageWithURL:[NSURL URLWithString:[self.imgArr[indexPath.row - 1] gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];
            
            if (self.type == GCUserInfoPhotoCellTypeMineAlbum) {
                if (self.imgItemArrs.count > (indexPath.row - 1)) {
                    QX9_GCAlbumPhotoModel_MY7 * photo = self.imgItemArrs[indexPath.row - 1];
                    if ([photo isKindOfClass:QX9_GCAlbumPhotoModel_MY7.class] && photo.status == 0) {
                        _statusLb.hidden = NO;
                    }else if ([photo isKindOfClass:QX9_GCAlbumPhotoModel_MY7.class] && photo.status == 2){
                        _failLb .hidden  = NO;
                    }
                }
            }
        }
    } else {
        
        [imgV sd_setImageWithURL:[NSURL URLWithString:[self.imgArr[indexPath.row] gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_Default];
        
    }

    return cell;
}



#pragma mark- CollectionView Delegate
- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    !self.photoItemClickBlk?:self.photoItemClickBlk(self.type,(int)indexPath.row);
}

#pragma mark- Getting
 
- (UICollectionView *)collectionV {
    if (!_collectionV) {
        __weak typeof(self) weakSelf = self;
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 10;
        layout.minimumInteritemSpacing = 10;
        layout.itemSize = CGSizeMake(60, 60);
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _collectionV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        //     _collectionV.contentInset = UIEdgeInsetsMake(0,BLScaleWidth(36), 0, 0);
        _collectionV.showsHorizontalScrollIndicator = NO;
        _collectionV.showsVerticalScrollIndicator = NO;
        _collectionV.delegate = self;
        _collectionV.dataSource = self;
        _collectionV.backgroundColor = [UIColor whiteColor];
        
        
        [_collectionV registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:@"GCUserInfoPhotoCell"];
        
        SideRefreshFooter *refreshFooter = [SideRefreshFooter refreshWithLoadAction:^{
            
            !weakSelf.footerBlk?:weakSelf.footerBlk();
        }];
        refreshFooter.hideMessage = YES;
        self.refreshFooter = refreshFooter;
        _collectionV.sideRefreshFooter = refreshFooter;
    }
    return _collectionV;
}


- (NSMutableArray *)imgArr {
    if (!_imgArr) {
        _imgArr = [NSMutableArray array];
    }
    return _imgArr;
}

@end
