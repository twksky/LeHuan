//
//  QX9_GCMineSecondOpCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/1/23.
//

#import "QX9_GCMineSecondOpCell_MY7.h"
#import "QX9_GCMineIconCollectionCell_MY7.h"
#import "GCPublic.h"


@interface QX9_GCMineSecondOpCell_MY7 ()<UICollectionViewDelegate,UICollectionViewDataSource>


@property (nonatomic, strong)UIView *container;

@property (nonatomic,strong)UICollectionView *aCollectionView;

@property (nonatomic ,strong)UILabel *titleLabel;

@end

@implementation QX9_GCMineSecondOpCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self _setupUI];
    }
    return self;
}


- (void)_setupUI
{
   
    CGFloat offsetX = 14;
    CGFloat offsetY = 14;
    CGFloat labelH = 14;
    CGFloat collectionViewHeight = [QX9_GCMineIconCollectionCell_MY7 itemHeight] * 2;
    
    CGFloat containerH = offsetY + labelH + collectionViewHeight;
    
    [self.contentView addSubview:self.container];
    
    self.container.backgroundColor = UIColor.whiteColor;
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.height.equalTo(@(containerH));
    }];
    
    
    [self.container addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(offsetY);
        make.left.offset(16);
        make.height.equalTo(@(labelH));
    }];
    

    [self.container addSubview:self.aCollectionView];
    
    [self.aCollectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom);
        make.left.right.bottom.offset(0);
        
    }];
    
}


- (UICollectionView *)aCollectionView
{
    if (!_aCollectionView) {
        CGFloat offsetX = 14;
        
        CGFloat collectionViewHeight = [QX9_GCMineIconCollectionCell_MY7 itemHeight] * 2;
        
        
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 0;
        layout.minimumInteritemSpacing = 0;
        layout.scrollDirection = UICollectionViewScrollDirectionVertical;
        CGRect frame = CGRectMake(offsetX, 0, Screen_W-offsetX*2,collectionViewHeight);
        
        _aCollectionView = [[UICollectionView alloc] initWithFrame:frame collectionViewLayout:layout];
        _aCollectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        _aCollectionView.showsVerticalScrollIndicator = NO;
        _aCollectionView.showsHorizontalScrollIndicator = NO;
        _aCollectionView.userInteractionEnabled = YES;
      
        _aCollectionView.backgroundColor = [UIColor clearColor];
        _aCollectionView.delegate = self;
        _aCollectionView.dataSource = self;
        _aCollectionView.scrollEnabled = NO;
        //[_aCollectionView registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:@"UICollectionViewCell"];
        [_aCollectionView registerClass:[QX9_GCMineIconCollectionCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass(QX9_GCMineIconCollectionCell_MY7.class)];
    }
    return _aCollectionView;
}

- (UIView *)container
{
    if (!_container) {
        _container = UIView.new;
        GCViewRadius(_container, 16);
    }
    return _container;
}

- (UILabel *)titleLabel
{
    if (!_titleLabel) {
        _titleLabel = UILabel.new;
        _titleLabel.font = Fnt(14);
        _titleLabel.text = @"常用功能";
        _titleLabel.textColor = Color(@"#000000");
        
    }
    return _titleLabel;
}

- (CGFloat)itemsWidth
{
    CGFloat offsetX = 15;
    CGFloat width = (Screen_W -offsetX*2-2)/4;
    return width;
}

- (void)setDataArray:(NSArray *)dataArray
{
    _dataArray = dataArray;
    [self.aCollectionView reloadData];
    
}

#pragma mark -- UICollectionViewDelegate,UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section{
    return self.dataArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath{
    QX9_GCMineIconCollectionCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass([QX9_GCMineIconCollectionCell_MY7 class]) forIndexPath:indexPath];
    QX9_GCMineOperationItem_MY7 *model = self.dataArray[indexPath.row];
   
    [cell updateCellWithData:model];
    
    return cell;
    
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat itemsWidth = [self itemsWidth];
    CGFloat itemsHeight = [QX9_GCMineIconCollectionCell_MY7 itemHeight];
    return CGSizeMake(itemsWidth,itemsHeight);
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    QX9_GCMineOperationItem_MY7 *model = self.dataArray[indexPath.row];
    !self.operationHandler ?: self.operationHandler(model.option);
}

@end
