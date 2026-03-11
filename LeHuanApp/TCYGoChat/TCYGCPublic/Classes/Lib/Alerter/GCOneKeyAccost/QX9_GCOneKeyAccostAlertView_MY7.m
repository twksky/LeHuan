//
//  QX9_GCOneKeyAccostAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/11.
//

#import "QX9_GCOneKeyAccostAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "GCApi+Public.h"

@interface QX9_GCOneKeyAccostAlertView_MY7 ()<UICollectionViewDelegate, UICollectionViewDataSource,UICollectionViewDelegateFlowLayout>

//@property (nonatomic ,strong)UIView *container;
@property (nonatomic ,strong)UIImageView *bgImgView;
@property (nonatomic ,strong)UIButton *accostBtn;
//@property (nonatomic ,strong)UIImageView *registerImgView;

@property (nonatomic ,strong)UILabel *titleLabel;


@property (nonatomic ,strong)UIImageView *leftLine;
@property (nonatomic ,strong)UIImageView *rightLine;

@property (nonatomic, strong)UILabel *tipsLabel;

@property (nonatomic, strong) UICollectionView *collectionView;

@property (nonatomic, strong) UIButton *refreshBtn;

@property (nonatomic, strong) UIImageView *closeImgView;

@property (nonatomic, strong)QX9_GCOneKeyAccostModel_MY7 *model;


@end

@implementation QX9_GCOneKeyAccostAlertView_MY7


- (instancetype)initWithModel:(QX9_GCOneKeyAccostModel_MY7 *)model
{
    self = [super init];
    if(self){
        
        _model = model;
        
        self.backgroundColor = UIColor.clearColor;
        self.frame = [UIScreen mainScreen].bounds;
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    [self addSubview:self.bgImgView];
    [self addSubview:self.accostBtn];
    
    CGFloat imgRate = (float) self.bgImgView.image.size.height/self.bgImgView.image.size.width;
    
    CGFloat offsetX = 40;
    
    CGFloat bgWidth = Screen_W - offsetX*2;
    CGFloat bgHeight = imgRate *bgWidth;
    
    float bgRateH = (float) bgHeight/418.0f;
    //float bgRateW = (float) bgWidth/287.0f;
    
    [self.bgImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(bgWidth));
        make.height.equalTo(@(bgHeight));
    }];
    
    
    // 关闭按钮
    CGFloat closeImgY = bgRateH *62;
    [self.bgImgView addSubview:self.closeImgView];
    [self.closeImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.bgImgView.mas_left).offset(10);
        make.top.equalTo(self.bgImgView.mas_top).offset(closeImgY);
        make.width.equalTo(@(28));
    }];
    
    CGFloat registerImgY = bgRateH *96;
    [self.bgImgView addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgImgView.mas_top).offset(registerImgY);
        make.centerX.equalTo(self.bgImgView.mas_centerX);
        make.width.equalTo(@(120));
        make.height.equalTo(@(32));
    }];
    
    [self.bgImgView addSubview:self.leftLine];
    [self.bgImgView addSubview:self.rightLine];
    
    [self.leftLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.right.equalTo(self.titleLabel.mas_left).offset(-10);
        make.width.equalTo(@(40));
        make.height.equalTo(@(2));
    }];
    [self.rightLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.titleLabel.mas_centerY);
        make.left.equalTo(self.titleLabel.mas_right).offset(10);
        make.width.equalTo(@(40));
        make.height.equalTo(@(2));
    }];
    // tips
    [self.bgImgView addSubview:self.tipsLabel];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(5);
        make.right.equalTo(self.bgImgView.mas_right);
        make.left.equalTo(self.bgImgView.mas_left);
    }];
    
    //float btBottomY = bgRateH * 28;
    float btBottomY = 0;
    [self.accostBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgImgView.mas_bottom).offset(-btBottomY);
        make.centerX.equalTo(self.bgImgView.mas_centerX);
        make.height.equalTo(@(44));
        make.width.equalTo(@(130));
    }];
    
    //搭讪头像
    
    CGFloat refrehBtnH = 40;
    
   // CGFloat spaceOffsetX = 17*bgRateW;
    
    CGFloat spaceOffsetX = 0;
    
    CGFloat refreshBtnOffsetX  = spaceOffsetX + 16;
    
    [self.bgImgView addSubview:self.refreshBtn];
    [self.refreshBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.accostBtn.mas_top).offset(-10);
        make.right.equalTo(self.bgImgView.mas_right).offset(-refreshBtnOffsetX);
        make.width.equalTo(@(80));
        make.height.equalTo(@(refrehBtnH));
    }];
    
    CGFloat boxWidth = bgWidth-spaceOffsetX*2;
    
    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 9;
    layout.minimumInteritemSpacing = 9;
   // layout.headerReferenceSize = CGSizeMake(Screen_W-32, 176);
    CGFloat width = (boxWidth - 16 * 2 - 9 * 2) / 3 - 3;
    CGFloat height = width;
    layout.itemSize = CGSizeMake(width, height);
    layout.scrollDirection = UICollectionViewScrollDirectionVertical;
    
    _collectionView = [[UICollectionView alloc] initWithFrame:CGRectMake(spaceOffsetX, 100, boxWidth, height*2) collectionViewLayout:layout];
    _collectionView.showsHorizontalScrollIndicator = NO;
    _collectionView.showsVerticalScrollIndicator = NO;
    _collectionView.alwaysBounceVertical = YES;
    _collectionView.delegate = self;
    _collectionView.dataSource = self;
    _collectionView.backgroundColor = [UIColor clearColor];
    _collectionView.scrollEnabled = YES;
   // _collectionView.hidesFooterWhenNoMoreData = YES;
    [_collectionView registerClass:[QX9_OneKeyUserCell_MY7 class] forCellWithReuseIdentifier:NSStringFromClass([QX9_OneKeyUserCell_MY7 class])];
    [self.bgImgView addSubview:_collectionView];
    
    
    [_collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tipsLabel.mas_bottom).offset(10);
        make.centerX.equalTo(self.bgImgView.mas_centerX);
        make.width.equalTo(@(boxWidth));
        make.bottom.equalTo(self.refreshBtn.mas_top).offset(-0);
    }];
    
}


#pragma mark - getter

//- (UIView *)container
//{
//    if(!_container){
//        _container = UIView.new;
//        _container.backgroundColor = UIColor.clearColor;
//    }
//    return _container;
//}



- (UIImageView *)closeImgView
{
    if(!_closeImgView){
        _closeImgView = UIImageView.new;
        _closeImgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(closeAction)];
        [_closeImgView addGestureRecognizer:tap];
        _closeImgView.image = [GCModuleService imageNamed:@"alertBigClose"];
        
    }
    return _closeImgView;
}



- (UIImageView *)bgImgView
{
    if(!_bgImgView){
        _bgImgView = UIImageView.new;
        _bgImgView.image = [GCModuleService imageNamed:@"accost_bg"];
        _bgImgView.userInteractionEnabled = YES;
    }
    return _bgImgView;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Bold(24);
        _titleLabel.text = @"今日缘分";
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.textColor = UIColor.whiteColor;
    }
    return _titleLabel;
}

- (UIImageView *)leftLine
{
    if(!_leftLine){
        _leftLine = UIImageView.new;
        _leftLine.image = [GCModuleService imageNamed:@"accost_left"];
    }
    return _leftLine;
}

- (UIImageView *)rightLine
{
    if(!_rightLine){
        _rightLine = UIImageView.new;
        _rightLine.image = [GCModuleService imageNamed:@"accost_right"];
    }
    return _rightLine;
}

- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.textColor = GCColor_Text3;
        _tipsLabel.textAlignment = NSTextAlignmentCenter;
        _tipsLabel.font = GCFont_Regular(14);
        _tipsLabel.numberOfLines = 0;
        _tipsLabel.text = @"爱神已为你牵线有缘人\n快去和她发消息吧";
    }
    return _tipsLabel;
}

- (UIButton *)accostBtn
{
    if(!_accostBtn){
        _accostBtn = UIButton.new;
        _accostBtn.backgroundColor = [UIColor colorWithRed:220/255.0f green:117/255.0f blue:140/255.0f alpha:1.0f];
        _accostBtn.layer.cornerRadius = 5.0f;
        _accostBtn.titleLabel.font = GCFont_Bold(16);
        [_accostBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_accostBtn setTitle:@"免费聊天" forState:UIControlStateNormal];
        _accostBtn.layer.borderColor = UIColor.whiteColor.CGColor;
        _accostBtn.layer.borderWidth = 2.0f;
        [_accostBtn addTarget:self action:@selector(accostActions) forControlEvents:UIControlEventTouchUpInside];
    }
    return _accostBtn;
}

- (UIButton *)refreshBtn
{
    if(!_refreshBtn){
        _refreshBtn = UIButton.new;
        [_refreshBtn setImage:[GCModuleService imageNamed:@"refresh_small"] forState:UIControlStateNormal];
        [_refreshBtn setTitle:@"换一换" forState:UIControlStateNormal];
        _refreshBtn.titleLabel.font = GCFont_Regular(16);
        [_refreshBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_refreshBtn addTarget:self action:@selector(refreshActions) forControlEvents:UIControlEventTouchUpInside];
        [_refreshBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:5];
    }
    return _refreshBtn;
}


#pragma mark - UICollectionViewDelegate && UICollectionViewDataSource

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.model.user.count;
   // return 6;
}

- (__kindof UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCOneKeyAccostUserModel_MY7 *item = [self.model.user objectAtIndex:indexPath.row];
    if (!item) {
        return UICollectionViewCell.new;
    }
    QX9_OneKeyUserCell_MY7 *cell = [collectionView dequeueReusableCellWithReuseIdentifier:NSStringFromClass(QX9_OneKeyUserCell_MY7.class) forIndexPath:indexPath];
    [cell updateItemsCell:item];
   
    return cell;
}



- (UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0,16,0,16);
}


- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath
{
    QX9_GCOneKeyAccostUserModel_MY7 *item = self.model.user[indexPath.row];
    
    item.checked = !item.checked;
    [self.collectionView reloadData];
}

#pragma mark - actions

- (void)accostActions
{
   // [MWAlerter hideAlerterId:GCAlerterId_OneKeyAccostAlert];
    [self requestOneKeyAccost];
}

- (void)refreshActions
{
    [self getOneKeyAccostList];
}

- (void)closeAction
{
    [MWAlerter hideAlerterId:GCAlerterId_OneKeyAccostAlert];
}

#pragma mark - 接口请求

- (void)getOneKeyAccostList
{
   
    WeakSelf(self)
    [[[self.api makeDataClass:QX9_GCOneKeyAccostModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
            
        if(!response.isSuccess){
            return;
        }
        weakself.model = (QX9_GCOneKeyAccostModel_MY7 *)response.data;
        [weakself.collectionView reloadData];
        
    }]getOneKeyAccostList];
}

- (void)requestOneKeyAccost
{
    
    
    NSMutableArray *ids = [[NSMutableArray alloc] init];
   // WeakSelf(self)
    [self.model.user enumerateObjectsUsingBlock:^(QX9_GCOneKeyAccostUserModel_MY7*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        //StrongSelf(self)
        if (obj.userId > 0 && obj.checked) {
            [ids addObject:@(obj.userId)];
        }
    }];
    
    
    if(ids.count <=0 ){
        MWToast.show(@"请至少选择一个搭讪对象哦~");
        return;
    }
    
    self.accostBtn.userInteractionEnabled = NO;
    
    WeakSelf(self)
    [[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeCompletionHandler:^(MWResponseModel *response) {
        
        weakself.accostBtn.userInteractionEnabled = YES;
        if(!response.isSuccess){
            return;
        }
        
//        [weakself postNotifcation];
        MWToast.show(@"搭讪成功");
        [MWAlerter hideAlerterId:GCAlerterId_OneKeyAccostAlert];
        
        
    }]requestOneKeyAccost:ids] ;
}

//- (void)postNotifcation
//{
//    MWCache.isFreeChatCountDown = YES;
//    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_HasFreeChatSuccess object:nil];
//}

@end


#pragma mark - itemsCell

@interface QX9_OneKeyUserCell_MY7 ()

@property (nonatomic, strong)UIImageView *iconView;
    
@property (nonatomic ,strong)UIImageView *onlineImg;

@property (nonatomic ,strong)QX9_GCOneKeyAccostUserModel_MY7 *userModel;

@property (nonatomic ,strong)UIImageView *gouImageView;

@end

@implementation QX9_OneKeyUserCell_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.backgroundColor = UIColor.clearColor;
        [self configUI];
       
    }
    return self;
}


- (void)configUI
{
    
    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.gouImageView];

    CGFloat spaceX= 2;
    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(spaceX);
        make.left.equalTo(self.contentView.mas_left).offset(spaceX);
        make.right.equalTo(self.contentView.mas_right).offset(-spaceX);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-spaceX);
    }];
    
    [self.gouImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.iconView.mas_bottom);
        make.right.equalTo(self.iconView.mas_right);
        make.height.width.equalTo(@(20));
    }];
    
//    [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.bottom.equalTo(self.iconView.mas_bottom);
//        make.right.equalTo(self.iconView.mas_right);
//        make.height.width.equalTo(@(12));
//    }];
    
}

- (void)updateItemsCell:(id)model
{
    _userModel = model;
  //  self.iconView.backgroundColor = UIColor.redColor;
    
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:[_userModel.icon gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
    self.gouImageView.image = _userModel.checked ? [GCModuleService imageNamed:@"newer_gou"]:[GCModuleService imageNamed:@"newer_quan"];
}


#pragma mark - Getter

- (UIImageView *)onlineImg
{
    if(!_onlineImg){
        _onlineImg = [UIImageView new];
        _onlineImg.clipsToBounds = YES;
        _onlineImg.layer.cornerRadius = 6;
        _onlineImg.layer.borderColor = UIColor.whiteColor.CGColor;
        _onlineImg.layer.borderWidth = 2;
        _onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
    }
    return _onlineImg;
}
    


- (UIImageView *)gouImageView
{
    if(!_gouImageView){
        _gouImageView = UIImageView.new;
    }
    return _gouImageView;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.layer.cornerRadius = 6.0f;
        _iconView.clipsToBounds = YES;
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
        _iconView.userInteractionEnabled = YES;
    }
    return _iconView;
}
    
    
    
    


@end
