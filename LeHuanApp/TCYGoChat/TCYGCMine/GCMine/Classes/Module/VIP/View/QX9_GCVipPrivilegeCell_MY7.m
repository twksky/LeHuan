//
//  GCVipPrivilegeCell.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipPrivilegeCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCVipPrivilegeCollectionViewCell_MY7.h"
#import "QX9_GCVipPrivilegeViewLayout_MY7.h"
#import "QX9_GCVipPrivilegeModel_MY7.h"
#import "QX9_GCVipDetailView_MY7.h"


@interface QX9_GCVipPrivilegeCell_MY7 ()<UICollectionViewDelegate,
UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>


@property (nonatomic, strong) UIImageView *topBgImg;
@property (nonatomic, strong) UILabel *topLabel;
@property (nonatomic, strong) UIView *container;
@property (nonatomic,strong)UICollectionView *aCollectionView;
@property (nonatomic, strong)NSMutableArray *dataArray;

@end

@implementation QX9_GCVipPrivilegeCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews
{
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    [self.contentView addSubview:self.container];
    [self.contentView addSubview:self.topBgImg];
    

    CGFloat topY = 20;
    
    CGFloat topTipsH = 38;
    CGFloat topTipsW = 6.56 *topTipsH;
    
    float quanRate = 0.26;
    CGFloat quanH = quanRate *topTipsH;
    CGFloat offsetX = 16;
   // CGFloat containerH = 270;
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.left.equalTo(self.contentView.mas_left).offset(offsetX);
        make.right.equalTo(self.contentView.mas_right).offset(-offsetX);
        make.bottom.equalTo(self.contentView.mas_bottom);
        //make.height.equalTo(@(containerH));
    }];
    
    [self.topBgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY-quanH);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.equalTo(@(topTipsH));
        make.width.equalTo(@(topTipsW));
    }];
    
    [self.topBgImg addSubview:self.topLabel];
    [self.topLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.topBgImg.mas_centerY).offset(0);
        make.centerX.equalTo(self.topBgImg.mas_centerX);
        make.height.equalTo(@(18));
    }];
    
    [self.container addSubview:self.aCollectionView];
    
    self.topLabel.text = [NSString stringWithFormat:@"个性化体验%@大权限",@(self.dataArray.count)];

}




#pragma mark - getter

- (NSMutableArray *)dataArray
{
    if(!_dataArray){
        _dataArray = [NSMutableArray array];
        QX9_GCVipPrivilegeModel_MY7 *model = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];

        model.type = GCVipPrivilegeTypeChat;
        model.imgIcon = @"vip_chat";
        
        QX9_GCVipPrivilegeModel_MY7 *model2 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];
 
        model2.type = GCVipPrivilegeTypeVideo;
        model2.imgIcon = @"vip_video_discount";
        
        QX9_GCVipPrivilegeModel_MY7 *model3 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];

        model3.type = GCVipPrivilegeTypeDaShan;
        model3.imgIcon = @"vip_dashan";
        
        QX9_GCVipPrivilegeModel_MY7 *model4 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];

        model4.type = GCVipPrivilegeTypeVisitHistory;
        model4.imgIcon = @"vip_history";
        
        QX9_GCVipPrivilegeModel_MY7 *model5 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];
    
        model5.type = GCVipPrivilegeTypeRecommend;
      
        
        QX9_GCVipPrivilegeModel_MY7 *model6 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];
       
        model6.type = GCVipPrivilegeTypeHotMoment;
        model6.imgIcon = @"vip_hot_moment";
        
        QX9_GCVipPrivilegeModel_MY7 *model7 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];
   
        model7.type = GCVipPrivilegeTypeSpecialColor;
        model7.imgIcon = @"vip_change_color";
        
        QX9_GCVipPrivilegeModel_MY7 *model8 = [[QX9_GCVipPrivilegeModel_MY7 alloc] init];
 
        model8.type = GCVipPrivilegeTypeSpecialTag;
        model8.imgIcon = @"vip_special_tag";
        [_dataArray addObjectsFromArray:@[model,model2,model3,model4,model5,model6,model7,model8]];

    }
    return _dataArray;
}

- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.layer.cornerRadius = 10;
        _container.backgroundColor = [UIColor colorWithHexString:@"fff2ec"];
    }
    return _container;
}

- (UIImageView *)topBgImg
{
    if(!_topBgImg){
        _topBgImg = UIImageView.new;
        _topBgImg.image = [GCMineModuleService imageNamed:@"vip_top_tag"];
    }
    return _topBgImg;
}

- (UILabel *)topLabel
{
    if(!_topLabel){
        _topLabel = UILabel.new;
        _topLabel.textColor = UIColor.whiteColor;
        _topLabel.textAlignment = NSTextAlignmentCenter;
        _topLabel.font = GCFont(16);
    }
    return _topLabel;
}


- (UICollectionView *)aCollectionView
{
    if (!_aCollectionView) {
        CGFloat topTitleViewHeight = 30;
        
        //CGFloat noticeViewHeight = [CSXLightPublicNoticeView viewHeight];
        CGFloat offsetX = [QX9_GCVipPrivilegeViewLayout_MY7 whiteSuperX];
        
        //UICollectionViewFlowLayout *flowLayout = [[UICollectionViewFlowLayout alloc] init];
        //flowLayout.scrollDirection = UICollectionViewScrollDirectionVertical;
        QX9_GCVipPrivilegeViewLayout_MY7 *flowLayout = [[QX9_GCVipPrivilegeViewLayout_MY7 alloc] init];
        CGFloat collectionViewWidth = [QX9_GCVipPrivilegeViewLayout_MY7 collectionViewWidth];
        
        CGFloat viewHeight = [QX9_GCVipPrivilegeCell_MY7 collectionViewHeight:8];
        
        CGRect frame = CGRectMake(offsetX, topTitleViewHeight, collectionViewWidth,viewHeight);
        
        _aCollectionView = [[UICollectionView alloc] initWithFrame:frame collectionViewLayout:flowLayout];
        _aCollectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
        _aCollectionView.showsVerticalScrollIndicator = NO;
        _aCollectionView.showsHorizontalScrollIndicator = NO;
        _aCollectionView.backgroundColor = [UIColor clearColor];
        _aCollectionView.delegate = self;
        _aCollectionView.dataSource = self;
        _aCollectionView.scrollEnabled = NO;
        //[_aCollectionView registerClass:[UICollectionViewCell class] forCellWithReuseIdentifier:@"UICollectionViewCell"];
        [_aCollectionView registerClass:[QX9_GCVipPrivilegeCollectionViewCell_MY7 class] forCellWithReuseIdentifier:@"GCVipPrivilegeCollectionViewCell"];
    }
    return _aCollectionView;
}



#pragma mark -
- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    
    return self.dataArray.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCVipPrivilegeCollectionViewCell_MY7 *classCell = [collectionView dequeueReusableCellWithReuseIdentifier:@"GCVipPrivilegeCollectionViewCell" forIndexPath:indexPath];
    QX9_GCVipPrivilegeModel_MY7 *model = self.dataArray[indexPath.item];
    [classCell updateItem:model];
    return classCell;

}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    [self showVipDetailIndex:indexPath.item];
    
}


- (void)showVipDetailIndex:(NSInteger)index
{
    QX9_GCVipDetailView_MY7 * vipDetailView = [[QX9_GCVipDetailView_MY7 alloc] init];
    vipDetailView.dataArray = self.dataArray;
    
    vipDetailView.selectIndex = index;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:vipDetailView alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    //    maker.style.backgroundColor = UIColor.clearColor;
    maker.alerterId = GCAlerterId_VipDetail;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    vipDetailView.hiddenBlock = ^{
        [alert hide];
    };
  
}

#pragma mark - public


+ (CGFloat)collectionViewHeight:(NSInteger )count
{
    CGFloat cellHeight = [QX9_GCVipPrivilegeViewLayout_MY7 cellHeight];
    CGFloat cell_top_SpaceY = [QX9_GCVipPrivilegeViewLayout_MY7 cell_top_SpaceY];
    CGFloat cell_cell_spaceY = [QX9_GCVipPrivilegeViewLayout_MY7 cell_cell_spaceY];
    CGFloat cell_bottom_SpaceY = [QX9_GCVipPrivilegeViewLayout_MY7 cell_Bottom_SpaceY];

    NSInteger coloum = 1;
    if(count <= 0){
        coloum = 1;
    }else{
        coloum = (count -1)/4 +1;
    }
    
    CGFloat height = ( coloum*cellHeight + (coloum -1)*cell_cell_spaceY) + (cell_top_SpaceY +cell_bottom_SpaceY);
    
    return height;
}



+ (CGFloat)cellHeight
{
    NSInteger count = 8;
    
    
    CGFloat topY = 20;
    
    CGFloat topTitleViewHeight = 30;
    CGFloat bottomOffseY = 15;
    CGFloat colletionViewHeight = [self collectionViewHeight:count];
    
    CGFloat height = topY +(topTitleViewHeight+bottomOffseY)+colletionViewHeight;
    
    return height;
}

@end
