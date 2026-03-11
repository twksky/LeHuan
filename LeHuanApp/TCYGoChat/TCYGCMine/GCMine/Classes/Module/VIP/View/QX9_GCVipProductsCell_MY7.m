//
//  GCVipProductsCell.m
//  GCMine
//
//  Created by Apple on 2023/4/6.
//

#import "QX9_GCVipProductsCell_MY7.h"
#import "QX9_GCVipProductViewLayout_MY7.h"
#import "QX9_GCVipProductCollectionCell_MY7.h"

@interface QX9_GCVipProductsCell_MY7 ()<UICollectionViewDelegate,
UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong)UICollectionView *aCollectionView;

@property (nonatomic,strong)NSMutableArray *dataArray;

@end

@implementation QX9_GCVipProductsCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews
{
    [self.contentView addSubview:self.aCollectionView];
}


#pragma mark - getters


- (UICollectionView *)aCollectionView
{
    if (!_aCollectionView) {
        CGFloat topTitleViewHeight = 0;
        
        //CGFloat noticeViewHeight = [CSXLightPublicNoticeView viewHeight];
        CGFloat offsetX = [QX9_GCVipProductViewLayout_MY7 whiteSuperX];
        
        //UICollectionViewFlowLayout *flowLayout = [[UICollectionViewFlowLayout alloc] init];
        //flowLayout.scrollDirection = UICollectionViewScrollDirectionVertical;
        QX9_GCVipProductViewLayout_MY7 *flowLayout = [[QX9_GCVipProductViewLayout_MY7 alloc] init];
        CGFloat collectionViewWidth = [QX9_GCVipProductViewLayout_MY7 collectionViewWidth];
        
        CGFloat viewHeight = [QX9_GCVipProductViewLayout_MY7 cell_top_SpaceY] + [QX9_GCVipProductViewLayout_MY7 cell_Bottom_SpaceY] +[QX9_GCVipProductViewLayout_MY7 cellHeight];
        
        CGRect frame = CGRectMake(offsetX, topTitleViewHeight, collectionViewWidth,viewHeight);
        
        _aCollectionView = [[UICollectionView alloc] initWithFrame:frame collectionViewLayout:flowLayout];
        _aCollectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        _aCollectionView.showsVerticalScrollIndicator = NO;
        _aCollectionView.showsHorizontalScrollIndicator = NO;
        _aCollectionView.backgroundColor = [UIColor whiteColor];
        _aCollectionView.delegate = self;
        _aCollectionView.dataSource = self;
       // _aCollectionView.scrollEnabled = NO;
        //[_aCollectionView registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:@"UICollectionViewCell"];
        [_aCollectionView registerClass:[QX9_GCVipProductCollectionCell_MY7 class] forCellWithReuseIdentifier:@"GCVipProductCollectionCell"];
    }
    return _aCollectionView;
}


- (void)updateItems:(NSMutableArray *)dataArray
{
    _dataArray = dataArray;
    [self.aCollectionView reloadData];
}


#pragma mark -
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    return self.dataArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCVipProductCollectionCell_MY7 *classCell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCVipProductCollectionCell" forIndexPath:indexPath];
    QX9_GCVipProductModel_MY7 *model = self.dataArray[indexPath.item];
    [classCell updateItems:model];
    return classCell;

}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    
    if(self.updateIndex){
        self.updateIndex(indexPath.item);
    }
    
    for (QX9_GCVipProductModel_MY7 *model in self.dataArray) {
        model.hasSelect = NO;
    }
    QX9_GCVipProductModel_MY7 *selectModel = self.dataArray[indexPath.item];
    selectModel.hasSelect = YES;
    [self.aCollectionView reloadData];
    
}

+ (CGFloat)cellHeight
{
    CGFloat viewHeight = [QX9_GCVipProductViewLayout_MY7 cell_top_SpaceY] + [QX9_GCVipProductViewLayout_MY7 cell_Bottom_SpaceY] +[QX9_GCVipProductViewLayout_MY7 cellHeight];
    return viewHeight;
    
}

@end
