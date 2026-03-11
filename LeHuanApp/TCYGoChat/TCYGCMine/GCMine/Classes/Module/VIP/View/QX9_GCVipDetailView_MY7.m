//
//  GCVipDetailView.m
//  GCMine
//
//  Created by Apple on 2023/4/10.
//

#import "QX9_GCVipDetailView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCPageControl_MY7.h"
#import "QX9_GCVipDetailCollectionViewCell_MY7.h"

@interface QX9_GCVipDetailView_MY7 ()<UICollectionViewDataSource, UICollectionViewDelegate,UIScrollViewDelegate>

@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UIButton *closeBtn;

@property (nonatomic, weak) UICollectionView *mainView; // 显示图片的collectionView
@property (nonatomic, weak) UICollectionViewFlowLayout *flowLayout;
@property (nonatomic, strong)QX9_GCPageControl_MY7 *pageCtl;



@end

@implementation QX9_GCVipDetailView_MY7

- (instancetype)init {
    if (self = [super init]) {
        self.backgroundColor = [UIColor clearColor];
        [self setUpUIData];
    
        //[self setupUIData];
        //[self setupView];
    }
    return self;
}



- (void)setUpUIData
{
    self.frame = [UIScreen mainScreen].bounds;
    
    [self addSubview:self.container];
    
   // CGFloat containerH = 260;
    CGFloat offsetX = 30;
    
//    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(self.mas_centerX);
//        make.centerY.equalTo(self.mas_centerY);
//        make.height.equalTo(@(containerH));
//        make.width.equalTo(@(Screen_W - 2*offsetX));
//    }];
    
    CGFloat btnOffsetY = 0;
    CGFloat btnHeight = 44;
    
    [self.container addSubview:self.closeBtn];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(btnOffsetY);
        make.right.equalTo(self.container.mas_right);
        make.height.width.equalTo(@(44));
    }];
    
    CGFloat collectionSpaceY = 0;
    
    CGFloat collectionY = btnOffsetY + btnHeight + collectionSpaceY;
    
    CGFloat collectionH = 240;
    
    CGRect cFrame = CGRectMake(0, collectionY, Screen_W - 2*offsetX, collectionH);
    
    
    // collectionView
    if(!_mainView){
        [self setupMainView:cFrame];
    }
    
    [_mainView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.closeBtn.mas_bottom).offset(collectionSpaceY);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(collectionH));
    }];
    
    CGFloat pageCtlSpaceY = 7;
    
    CGFloat pageHeight = 7;
    
    [self addSubview:self.pageCtl];
    [self.pageCtl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mainView.mas_bottom).offset(pageCtlSpaceY);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(pageHeight));
    }];
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.bottom.equalTo(self.pageCtl.mas_bottom).offset(40);
        make.width.equalTo(@(Screen_W - 2*offsetX));
    }];
    
   
    
}


// 设置显示图片的collectionView
- (void)setupMainView:(CGRect)frame
{
    UICollectionViewFlowLayout *flowLayout = [[UICollectionViewFlowLayout alloc] init];
    flowLayout.minimumLineSpacing = 0;
    flowLayout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    flowLayout.itemSize = CGSizeMake(frame.size.width, frame.size.height);
    _flowLayout = flowLayout;
    
    UICollectionView *mainView = [[UICollectionView alloc] initWithFrame:frame collectionViewLayout:flowLayout];
    mainView.backgroundColor = [UIColor clearColor];
    mainView.pagingEnabled = YES;
    mainView.showsHorizontalScrollIndicator = NO;
    mainView.showsVerticalScrollIndicator = NO;
    [mainView registerClass:[QX9_GCVipDetailCollectionViewCell_MY7 class] forCellWithReuseIdentifier:@"GCVipDetailCollectionViewCell"];
    mainView.dataSource = self;
    mainView.delegate = self;
    mainView.scrollsToTop = NO;
    [self addSubview:mainView];
    _mainView = mainView;
}

#pragma mark - getter

- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.backgroundColor = UIColor.whiteColor;
        _container.layer.cornerRadius = 16;
    
    }
    return _container;
}

- (UIButton *)closeBtn
{
    if(!_closeBtn){
        _closeBtn = UIButton.new;
        [_closeBtn setImage:[GCMineModuleService imageNamed:@"vip_close"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeActions) forControlEvents:UIControlEventTouchUpInside];
        
    }
    return _closeBtn;
}


- (QX9_GCPageControl_MY7 *)pageCtl {
    if (!_pageCtl) {
        _pageCtl = [[QX9_GCPageControl_MY7 alloc] init];
        _pageCtl.hidesForSinglePage = YES;
        _pageCtl.dotSize = CGSizeMake(10, 10);
        _pageCtl.padding = 5;
        //_pageCtl.dotImage = [GCModuleService imageNamed:@"banner_page_normal"];
        //_pageCtl.currentDotImage = [GCModuleService imageNamed:@"banner_page_select"];
        //_pageCtl.pageIndicatorTintColor =
        //_pageCtl.currentPageIndicatorTintColor = [UIColor colorWithRed:231/255.0f green:231/255.0f blue:233/255.0f alpha:1.0f];
        
        _pageCtl.pageIndicatorTintColor = [UIColor colorWithHexString:@"#e7e6eb"];
        _pageCtl.currentPageIndicatorTintColor = [UIColor colorWithHexString:@"#ff709b"];
        //_pageCtl.useImage = YES;
        _pageCtl.alignment = GCPageControlAlignmentCenter;
    }
    return _pageCtl;
}


- (void)setDataArray:(NSArray *)dataArray
{
    _dataArray = dataArray;
    self.pageCtl.numberOfPages = dataArray.count;
    [self.mainView reloadData];
}


- (void)setSelectIndex:(NSInteger)selectIndex
{
    _selectIndex = selectIndex;
    self.pageCtl.currentPage = selectIndex;
    
    [_mainView scrollToItemAtIndexPath:[NSIndexPath indexPathForItem:selectIndex inSection:0] atScrollPosition:UICollectionViewScrollPositionNone animated:NO];
    
}




#pragma mark UICollectionViewDataSource && UICollectionViewDelegate

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return 8;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    QX9_GCVipDetailCollectionViewCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCVipDetailCollectionViewCell" forIndexPath:indexPath];
    
//    if(indexPath.item % 2 == 0){
//        cell.contentView.backgroundColor = [UIColor redColor];
//    }else{
//        cell.contentView.backgroundColor = [UIColor orangeColor];
//    }
    
    [cell updateItem:self.dataArray[indexPath.item]];
    
    return cell;
}
 

#pragma mark - UIScrollViewDelegate

- (void)scrollViewDidScroll:(UIScrollView *)scrollView
{
    int itemIndex = [self currentIndex];
    
    self.pageCtl.currentPage = itemIndex;
}

- (void)scrollViewDidEndScrollingAnimation:(UIScrollView *)scrollView
{
   
    int itemIndex = [self currentIndex];
    
    self.pageCtl.currentPage = itemIndex;

}

#pragma mark - actions

- (int)currentIndex
{
    int index = 0;
    if (_flowLayout.scrollDirection == UICollectionViewScrollDirectionHorizontal) {
        index = (_mainView.contentOffset.x + _flowLayout.itemSize.width * 0.5) / _flowLayout.itemSize.width;
    } else {
        index = (_mainView.contentOffset.y + _flowLayout.itemSize.height * 0.5) / _flowLayout.itemSize.height;
    }
    
    return MAX(0, index);
}

#pragma mark -public

- (void)closeActions
{
    if(self.hiddenBlock){
        self.hiddenBlock();
    }
}

@end
