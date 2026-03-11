//
//  GCGiftIMView.m
//  GCGift
//
//  Created by xqh on 2022/1/29.
//

#import "QX9_GCGiftIMView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModel.h>

#import "QX9_GCGiftStoreListCell_MY7.h"


static float kPadding = 9;


@interface QX9_GCGiftIMView_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource>

//礼物列表view
@property (nonatomic, strong) UICollectionView *collectionView;

@property (nonatomic, strong) NSArray *dataArrays;

@property (nonatomic, assign) GCGiftBagType bagType;

@end

@implementation QX9_GCGiftIMView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    

    self.collectionView.updatePageStateWhenReload = YES;
    self.collectionView.makePageState(MWPageStateEmptyData).image([GCGiftModuleService imageNamed:@"gift_bag_empty"]).title(@"空空如也").titleColor(GCColorFromString(@"#DBDBDD")).font(GCFont_Regular(14));
}

- (void)setDataSource:(NSArray *)dataSource andBageType:(GCGiftBagType)bagType {
    BOOL bagChange = NO;
    if (_bagType != bagType) {
        bagChange = YES;
    }
    _bagType = bagType;
    _dataSource = dataSource;
    if (!dataSource.count) {
//        self.dataArrays = nil;
        self.selectedModel = nil;
        if (self.didSelectIMGiftHandler) self.didSelectIMGiftHandler(self.selectedModel);
        [self.collectionView reloadData];
        return;
    }
//    NSMutableArray *arrayOfArrays = [NSMutableArray new];
//    NSUInteger itemsRemaining = dataSource.count;
//    int j = 0;
//    while(itemsRemaining) {
//        NSRange range = NSMakeRange(j, MIN(8, itemsRemaining));
//        NSArray *subLogArr = [dataSource subarrayWithRange:range];
//        [arrayOfArrays addObject:subLogArr];
//        itemsRemaining-=range.length;
//        j+=range.length;
//    }
//    self.dataArrays = arrayOfArrays.copy;
    if (self.selectedModel && !bagChange) {
        __block BOOL hasSame = NO;
        [_dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCGiftModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.gId == self.selectedModel.gId) {
                hasSame = YES;
                *stop = YES;
            }
        }];
        if (!hasSame) {
            self.selectedModel = dataSource[0];
        }
    } else {
        self.selectedModel = dataSource[0];
    }
    
    if (self.didSelectIMGiftHandler) self.didSelectIMGiftHandler(self.selectedModel);
    [self.collectionView reloadData];

}

- (void)setDataSource:(NSArray *)dataSource {
    _dataSource = dataSource;
    if (!dataSource.count) {
//        self.dataArrays = nil;
        self.selectedModel = nil;
        [self.collectionView reloadData];
        return;
    }
//    NSMutableArray *arrayOfArrays = [NSMutableArray new];
//    NSUInteger itemsRemaining = dataSource.count;
//    int j = 0;
//    while(itemsRemaining) {
//        NSRange range = NSMakeRange(j, MIN(8, itemsRemaining));
//        NSArray *subLogArr = [dataSource subarrayWithRange:range];
//        [arrayOfArrays addObject:subLogArr];
//        itemsRemaining-=range.length;
//        j+=range.length;
//    }
//    self.dataArrays = arrayOfArrays.copy;
    if (self.selectedModel) {
        __block BOOL hasSame = NO;
        [_dataSource enumerateObjectsWithOptions:NSEnumerationReverse usingBlock:^(GCGiftModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.gId == self.selectedModel.gId) {
                hasSame = YES;
                *stop = YES;
            }
        }];
        if (!hasSame) {
            self.selectedModel = dataSource[0];
        }
    } else {
        self.selectedModel = dataSource[0];
    }
    
    if (self.didSelectIMGiftHandler) self.didSelectIMGiftHandler(self.selectedModel);
    [self.collectionView reloadData];
}

#pragma mark - collection

#pragma mark - UICollectionViewDelegate, UICollectionViewDataSource

//- (NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView {
//    return  self.dataArrays.count;
//}

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.dataSource.count;// 8;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
//    NSArray *tempArr = self.dataArrays[indexPath.section];
//    if(indexPath.row >= tempArr.count) {
//        UICollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(UICollectionViewCell.class) forIndexPath:indexPath];
//        return cell;
//    }
    GCGiftModel *item = self.dataSource[indexPath.row];//  [self.dataArrays[indexPath.section] objectAtIndex:indexPath.row];
    if (!item) {
        UICollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(UICollectionViewCell.class) forIndexPath:indexPath];
        return cell;
    }
    QX9_GCGiftStoreListCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_GCGiftStoreListCell_MY7.class) forIndexPath:indexPath];
    [cell reloadWithIconUrl:item.staticSrc name:item.name coinCount:item.coin/100 bagNum:item.bagNum shiti:(self.bagType==GCGiftBagTypeShiti)?YES:NO];
    if (self.selectedModel.gId == item.gId) {
        [cell reloadBgColor: GCColorFromString(@"#F3F3F5")];
    } else {
        [cell reloadBgColor: UIColor.whiteColor];
    }
    return cell;
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
//    NSArray *tempArr = self.dataArrays[indexPath.section];
//    if (indexPath.row >= tempArr.count) {
//        return;
//    }
    
    GCGiftModel *model = self.dataSource[indexPath.row];// self.dataArrays[indexPath.section][indexPath.row];
    self.selectedModel = model;
    if (self.didSelectIMGiftHandler) self.didSelectIMGiftHandler(model);
    [self.collectionView reloadData];
}

#pragma mark - UICollectionViewDelegateFlowLayout

////定义每个UICollectionViewCell 的大小
//- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
//    CGFloat width = (collectionView.width -40) / 4;
//    CGFloat height = (collectionView.height -30)/2;
//    return CGSizeMake(ceilf(width), ceilf(height));
//}
//
////定义每个Section 的 margin
//- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
//    return UIEdgeInsetsMake(0, 0, 0, 0);//分别为上、左、下、右
//}
//
////每个section中不同的行之间的行间距
//- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumLineSpacingForSectionAtIndex:(NSInteger)section {
//    return 0;
//}
//
//- (CGFloat)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout*)collectionViewLayout minimumInteritemSpacingForSectionAtIndex:(NSInteger)section {
//    return 0;
//}

-(void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView{
    int x = scrollView.contentOffset.x/CGRectGetWidth(self.collectionView.frame);
    if (self.didSrollIndexIMGiftHandler) self.didSrollIndexIMGiftHandler(x);
}

#pragma mark - lazy

- (UICollectionView *)collectionView {
    if (!_collectionView) {
        
        CGFloat width = (Screen_W - 16 * 2 - kPadding * 3) / 4;
        CGFloat height = 103;

        GCGiftIMViewCollectionViewFlowLayout *layout = [[GCGiftIMViewCollectionViewFlowLayout alloc] init];
        layout.itemSize = CGSizeMake(width, height);
        layout.minimumLineSpacing = 2;
        layout.minimumInteritemSpacing = kPadding;
        layout.sectionInset = UIEdgeInsetsMake(0, 16, 0, 16);
        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        layout.itemCountPerRow = 4;
        layout.rowCount = 2;
        
//        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
//        layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;


        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.showsHorizontalScrollIndicator = NO;
        _collectionView.showsVerticalScrollIndicator = NO;
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        _collectionView.backgroundColor = [UIColor clearColor];
//        _collectionView.hidesFooterWhenNoMoreData = YES;
        [_collectionView registerClass:[QX9_GCGiftStoreListCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_GCGiftStoreListCell_MY7 class])];
        [_collectionView registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:NSStringFromClass([UICollectionViewCell class])];
        _collectionView.pagingEnabled = YES;
        [self addSubview:_collectionView];
        [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];

    }
    return _collectionView;
}

@end





@implementation GCGiftIMViewCollectionViewFlowLayout

- (void)prepareLayout {
    [super prepareLayout];

    self.allAttributes = [[NSMutableArray alloc] init];
    NSInteger lineNum = 1;
    NSInteger page = 0;

    CGFloat originX = self.collectionView.width ?: 0;
    CGFloat attWidth = self.itemSize.width;

    CGFloat attHeight = self.itemSize.height;

    NSInteger items = [self.collectionView numberOfItemsInSection:0];


    for (int i = 0 ; i < items; i ++) {

        NSIndexPath *index = [NSIndexPath indexPathForRow:i inSection:0];
        UICollectionViewLayoutAttributes *att = [UICollectionViewLayoutAttributes layoutAttributesForCellWithIndexPath:index];
        //因为我是一行显示4个，所以取计算4的余数，如果==0就换行，一来i = 0，所以lineNum初始值为0，从第一行开始添加
        if (i % self.itemCountPerRow == 0) {
            lineNum = lineNum == 0 ? 1 : 0;
        }
        //超过8个就加一页，让x坐标加上页数 * collectionview宽度
        if ((i/(self.itemCountPerRow*self.rowCount)) >= 0) {
            page = i / (self.itemCountPerRow*self.rowCount);
        }
        

        float x = (i % self.itemCountPerRow) * attWidth + (originX * (float)page) + self.sectionInset.left + (kPadding *(i % self.itemCountPerRow));
        
        
        //计算frame
        att.frame = CGRectMake(x, lineNum * (attHeight + self.minimumLineSpacing) + self.sectionInset.top, attWidth, attHeight);
        [self.allAttributes addObject:att];

    }

}


- (CGSize)collectionViewContentSize {
    NSInteger items = [self.collectionView numberOfItemsInSection:0];

    NSInteger pageAllItemCount = (self.itemCountPerRow*self.rowCount);
    NSInteger pages;
    if (items % pageAllItemCount == 0) {
        pages = items / pageAllItemCount;
    }else{
        pages = items / pageAllItemCount + 1;
    }

    return  CGSizeMake(self.collectionView.width *pages, 0);
}

- (NSArray<__kindof UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect {
    NSMutableArray *array = NSMutableArray.new;
    for (UICollectionViewLayoutAttributes *att in self.allAttributes) {
        if (CGRectIntersectsRect(rect, att.frame)) {
            [array addObject:att];
        }
    }

    return array;
}






@end
