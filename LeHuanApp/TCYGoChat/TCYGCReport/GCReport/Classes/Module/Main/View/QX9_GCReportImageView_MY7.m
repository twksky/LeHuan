//
//  GCReportImageView.m
//  GCReport
//
//  Created by pst on 2022/2/21.
//

#import "QX9_GCReportImageView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCReportImageCollectionViewCell_MY7.h"
#import <GCPublic/NSAttributedString+Extension.h>
@interface QX9_GCReportImageView_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout,QX9_GCReportImageCollectionViewCellDelegate_MY7>
/** titLab */
@property (nonatomic, strong) UILabel *titLab;
/** listcv */
@property (nonatomic, strong) UICollectionView *listCV;
/** 图片数组*/
@property (nonatomic, strong) NSMutableArray *imageArr;
@end

@implementation QX9_GCReportImageView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    [self titLab];
    [self listCV];
}

#pragma mark -- lazy

/** titLab */
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.attributedText = [NSAttributedString gc_attributedString1:@"" color1:GCColor_Main font1:GCFont_Regular(16) string2:@" 请提供对方违规证据的截图" color2:GCColor_Text4 font2:GCFont_Regular(16)];
        [self addSubview:_titLab];
        [_titLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.height.mas_equalTo(26);
            make.top.mas_equalTo(14);
        }];
    }
    return _titLab;
}

/** listCV */
- (UICollectionView *)listCV{
    if(!_listCV) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = (Screen_W - 26 * 2 - 73 * 4)/3.0;//
        layout.minimumInteritemSpacing = 0;
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _listCV = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _listCV.showsHorizontalScrollIndicator = NO;
        _listCV.delegate = self;
        _listCV.dataSource = self;
        _listCV.backgroundColor = [UIColor clearColor];
        [self addSubview:_listCV];
        // 标签
        [_listCV registerClass:[QX9_GCReportImageCollectionViewCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCReportImageCollectionViewCell_MY7 class])];
        [_listCV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.top.equalTo(self.titLab.mas_bottom).mas_offset(16);
            make.height.mas_equalTo(73);
        }];
    }
    return _listCV;
}
// 图片数组，最后一个元素空字符串代表添加图片
- (NSMutableArray *)imageArr {
    if (!_imageArr) {
        _imageArr = [[NSMutableArray alloc] init];
    }
    return _imageArr;
}

#pragma mark -- UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    if (self.imageArr.count == 3) {
        return self.imageArr.count;
    }
    else{
        return self.imageArr.count + 1;
    }
    
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    QX9_GCReportImageCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([QX9_GCReportImageCollectionViewCell_MY7 class]) forIndexPath:indexPath];
    if (indexPath.row == self.imageArr.count) {
        [cell updateWithImage:[UIImage new] indexPath:indexPath isAdd:YES];
    }
    else{
        [cell updateWithImage:self.imageArr[indexPath.row] indexPath:indexPath isAdd:NO];
    }
    cell.delegate = self;
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {

    return CGSizeMake(73,73);
}

-(void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row == self.imageArr.count) {
        if ([self.delegate respondsToSelector:@selector(didSelectItemAtIndexPath:image:isDidClearBtn:isDidAdd:)]) {
            [self.delegate didSelectItemAtIndexPath:indexPath image:[UIImage new] isDidClearBtn:NO isDidAdd:YES];
        }
    }
    else{
        if ([self.delegate respondsToSelector:@selector(didSelectItemAtIndexPath:image:isDidClearBtn:isDidAdd:)]) {
            [self.delegate didSelectItemAtIndexPath:indexPath image:self.imageArr[indexPath.row] isDidClearBtn:NO isDidAdd:NO];
        }
    }
    
}

#pragma mark -- action

// 刷新数据
-(void)reloadListWithImageArr:(NSMutableArray *)imageArr{
    [self.imageArr removeAllObjects];
    [self.imageArr addObjectsFromArray:imageArr];
    [self.listCV reloadData];
}

#pragma mark -- GCReportImageCollectionViewCellDelegate

// 点击删除照片
- (void)didClearImageWithInexPath:(NSIndexPath *)indexPath{
    if ([self.delegate respondsToSelector:@selector(didSelectItemAtIndexPath:image:isDidClearBtn:isDidAdd:)]) {
        [self.delegate didSelectItemAtIndexPath:indexPath image:self.imageArr[indexPath.row] isDidClearBtn:YES isDidAdd:NO];
    }
}

/// 获取图片显示的view
- (UIView *)getImageViewWithIndex:(NSInteger)index {
    if (index >= self.imageArr.count) {
        return nil;
    }
    QX9_GCReportImageCollectionViewCell_MY7 *cell = (QX9_GCReportImageCollectionViewCell_MY7 *)[self.listCV cellForItemAtIndexPath:[NSIndexPath indexPathForRow:index inSection:0]];
    return cell.picImg;
}
@end
