//
//  GCIntroduceEditImageView.m
//  GCMine
//
//  Created by pst on 2022/2/9.
//

#import "QX9_GCIntroduceEditImageView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCIntroduceEditImageCollectionViewCell_MY7.h"

@interface QX9_GCIntroduceEditImageView_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,GCIntroduceEditImageCollectionViewCellDelegate>
/** listcv */
@property (nonatomic, strong) UICollectionView *listCV;

@end

@implementation QX9_GCIntroduceEditImageView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

#pragma mark - data
-(void)setImageArr:(NSMutableArray *)imageArr{
    _imageArr = imageArr;
    [self.listCV reloadData];
}
#pragma mark -- UI

-(void)configSubviews{
    [self listCV];
}
/** listCV */
- (UICollectionView *)listCV{
    if(!_listCV) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 10;
        layout.minimumInteritemSpacing = 0;
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _listCV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _listCV.showsHorizontalScrollIndicator = NO;
        _listCV.contentInset = UIEdgeInsetsMake(0,16, 0, 16);
        _listCV.delegate = self;
        _listCV.dataSource = self;
        _listCV.backgroundColor = [UIColor clearColor];
        [self addSubview:_listCV];
        // 标签
        [_listCV registerClass:[QX9_GCIntroduceEditImageCollectionViewCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCIntroduceEditImageCollectionViewCell_MY7 class])];
        [_listCV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _listCV;
}

#pragma mark -- UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (self.imageArr.count == 2) {
        return self.imageArr.count;
    }
    else{
        return self.imageArr.count + 1;
    }
    
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    QX9_GCIntroduceEditImageCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([QX9_GCIntroduceEditImageCollectionViewCell_MY7 class]) forIndexPath:indexPath];
    if (indexPath.row == self.imageArr.count) {
        cell.imageUrl = @"";
    }
    else{
        cell.imageUrl = self.imageArr[indexPath.row];
    }
    
    cell.delegate = self;
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {

    return CGSizeMake(94,94);
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == self.imageArr.count) {
        if ([self.delegate respondsToSelector:@selector(didSelectItemAtIndexPath:imageUrl:)]) {
            [self.delegate didSelectItemAtIndexPath:indexPath imageUrl:@""];
        }
    }
    else{
        if ([self.delegate respondsToSelector:@selector(didSelectItemAtIndexPath:imageUrl:)]) {
            [self.delegate didSelectItemAtIndexPath:indexPath imageUrl:self.imageArr[indexPath.row]];
        }
    }
    
}

#pragma mark -- action



/// 获取图片显示的view
- (UIView *)getImageViewWithIndex:(NSInteger)index {
    if (index >= self.imageArr.count) {
        return nil;
    }
    QX9_GCIntroduceEditImageCollectionViewCell_MY7 *cell = (QX9_GCIntroduceEditImageCollectionViewCell_MY7 *)[self.listCV cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell.picImg;
}

#pragma mark - GCIntroduceEditImageCollectionViewCell
-(void)didClearImageWithImageUrl:(NSString *)imageUrl{
    if ([self.delegate respondsToSelector:@selector(didDeleteWithImageUrl:)]) {
        [self.delegate didDeleteWithImageUrl:imageUrl];
    }
    
    
}
@end
