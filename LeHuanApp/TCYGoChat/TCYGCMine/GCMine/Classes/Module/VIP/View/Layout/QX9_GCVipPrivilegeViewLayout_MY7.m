//
//  GCVipPrivilegeViewLayout.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipPrivilegeViewLayout_MY7.h"
#import "QX9_GCVipPrivilegeCollectionViewCell_MY7.h"

@interface QX9_GCVipPrivilegeViewLayout_MY7 ()

@property (nonatomic,assign)CGFloat cell_super_X;
@property (nonatomic,assign)CGFloat cell_cell_X;
@property (nonatomic,assign)CGFloat cell_top_Y;
@property (nonatomic,assign)CGFloat cell_cell_Y;
@property (nonatomic,assign)CGFloat cell_bottom_Y;
@property (strong,nonatomic) NSMutableArray<UICollectionViewLayoutAttributes *> *attributesArray;
@property (nonatomic,assign)CGFloat viewWidth;
@property (nonatomic,assign)CGFloat contentHeight;
@property (nonatomic,assign)CGFloat contentWidth;

@end

@implementation QX9_GCVipPrivilegeViewLayout_MY7

- (instancetype)init
{
    self = [super init];
    if (self) {
        
        self.cell_top_Y = [QX9_GCVipPrivilegeViewLayout_MY7 cell_top_SpaceY];
        self.cell_super_X = [QX9_GCVipPrivilegeViewLayout_MY7 cell_super_spaceX];
        self.cell_cell_Y = [QX9_GCVipPrivilegeViewLayout_MY7 cell_cell_spaceY];
        self.cell_cell_X = [QX9_GCVipPrivilegeViewLayout_MY7 cell_cell_spaceX];
        self.cell_bottom_Y = [QX9_GCVipPrivilegeViewLayout_MY7 cell_Bottom_SpaceY];
        
    }
    return self;
}



- (void)prepareLayout
{
    [super prepareLayout];
    self.viewWidth = [QX9_GCVipPrivilegeViewLayout_MY7 collectionViewWidth];
    
    self.attributesArray = [NSMutableArray array];
    
    NSInteger allSectionCount = [self.collectionView numberOfSections];
    
    for (NSInteger index = 0; index<allSectionCount; index++) {
        
        NSInteger itemCount = [self.collectionView numberOfItemsInSection:index];
        
        for (NSInteger j = 0; j<itemCount; j++) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForItem:j inSection:index];
            [self setItemFrameWithIndexPath:indexPath];
        }
    }
    
    if (self.attributesArray.count >0 ) {
        UICollectionViewLayoutAttributes *lastAttributes = self.attributesArray.lastObject;
        self.contentHeight = CGRectGetMaxY(lastAttributes.frame) + self.cell_bottom_Y;
        self.contentWidth = CGRectGetMaxX(lastAttributes.frame) + self.cell_super_X;
    }
}


//计算价格
- (void)setItemFrameWithIndexPath:(NSIndexPath *)indexPath
{
    CGFloat x = 0.0;
    CGFloat y = 0.0;
    
    CGFloat itemsWidth = [QX9_GCVipPrivilegeViewLayout_MY7 cellWidth];
    CGFloat itemsHeight= [QX9_GCVipPrivilegeViewLayout_MY7 cellHeight];
    
    
     UICollectionViewLayoutAttributes *lastAttributes = self.attributesArray.lastObject;
    
    if (!lastAttributes) {
        x = self.cell_super_X;
        y = self.cell_top_Y;
        
    }else{
        
        if ( CGRectGetMaxX(lastAttributes.frame) + self.cell_cell_X + itemsWidth + self.cell_super_X  > self.viewWidth+1){
            x = self.cell_super_X;
            y = CGRectGetMaxY(lastAttributes.frame) + self.cell_cell_Y;
        }else{
            x =  CGRectGetMaxX(lastAttributes.frame) + self.cell_cell_X;
            y = CGRectGetMinY(lastAttributes.frame);
        }
//        x =  CGRectGetMaxX(lastAttributes.frame) + self.cell_cell_X;
//        y = self.cell_top_Y;
    }
    
    UICollectionViewLayoutAttributes *attributes = [UICollectionViewLayoutAttributes layoutAttributesForCellWithIndexPath:indexPath];
    /** 添加frame */
    attributes.frame = CGRectMake(x, y, itemsWidth, itemsHeight);
    
    [self.attributesArray addObject:attributes];
}

#pragma mark - 布局

+ (CGFloat)whiteSuperX
{
    return 0;
}

+ (CGFloat)collectionViewWidth
{
    CGFloat whiteSuperX = [QX9_GCVipPrivilegeViewLayout_MY7 whiteSuperX];
    
    CGFloat width = UIScreen.mainScreen.bounds.size.width - 2*whiteSuperX - 16*2;
    
    return width;
}

+ (CGFloat)cell_top_SpaceY
{
    return 5;
}

+ (CGFloat)cell_super_spaceX
{
    return 14;
}

+ (CGFloat)cell_cell_spaceX
{
    return 15;
}

+ (CGFloat)cell_cell_spaceY
{
    return 8;
}

+ (CGFloat)cell_Bottom_SpaceY
{
    return 8;
}

+ (CGFloat)cellWidth
{
    CGFloat collectionViewWidth = [QX9_GCVipPrivilegeViewLayout_MY7 collectionViewWidth];
    
    CGFloat cell_super_spaceX = [QX9_GCVipPrivilegeViewLayout_MY7 cell_super_spaceX];
    CGFloat cell_cell_spaceX = [QX9_GCVipPrivilegeViewLayout_MY7 cell_cell_spaceX];
    
    CGFloat count = 4;
    
    CGFloat leftWidth = cell_super_spaceX*2 + (count-1)*cell_cell_spaceX;
    
    CGFloat width = (collectionViewWidth - leftWidth)/count;
    
    return floorf(width);
}

+ (CGFloat)cellHeight
{
    return [QX9_GCVipPrivilegeCollectionViewCell_MY7 itemHeight];
}

#pragma mark - 布局
//这个是返回所有 header, footer, item 属性的回调方法, 一定要实现
- (NSArray<UICollectionViewLayoutAttributes *> *)layoutAttributesForElementsInRect:(CGRect)rect {
    return self.attributesArray;
}

// 这里可以处理 uicollectionview 内容不够屏幕高度不能滑动的问题,只要把 contentsize.height 设置成比屏幕高度大就可以了
- (CGSize)collectionViewContentSize {
    
    return CGSizeMake(self.contentWidth, self.contentHeight);
}

@end
