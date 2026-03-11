//
//  QX9_GCHomeHeaderView_MY7.m
//  GCHome
//
//  Created by Apple on 2024/3/27.
//

#import "QX9_GCHomeHeaderView_MY7.h"
#import "QX9_GCHomeTVWallView_MY7.h"
#import "GCPublic.h"
#import "GCGlobalConfigModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "GCApi+Home.h"
#import "QX9_GCHomeTVWallView_MY7.h"
#import "QX9_GCTVWallModel_MY7.h"

#import "QX9_GCFreeCardModel_MY7.h"
//#import "QX9_GCMaleNewerAlertView_MY7.h"
#import "GCApi+Public.h"


@interface QX9_GCHomeHeaderView_MY7 ()


@property (nonatomic, strong)UIView *titleView;

@property (nonatomic, strong)QX9_GCHomeTVWallView_MY7 *tvWallView;

@property (nonatomic, strong)UIView *opView;

@property(nonatomic,strong)NSArray *listArray;

@property (nonatomic ,strong)UIImageView *leftImgView;



@property (nonatomic, strong)UIView *leftTipsView;
@property (nonatomic, strong)UIView *rightTipsView;

@property (nonatomic, assign)BOOL hiddenFreeVideoTag;

@end

@implementation QX9_GCHomeHeaderView_MY7


- (instancetype)init
{
    self = [super init];
    if (self) {
        [self setUpView];
    }
    return self;
}


- (void)setUpView
{
    self.backgroundColor = UIColor.clearColor;
    
    
    [self addSubview:self.titleView];
    
    CGFloat titleViewH = [QX9_GCHomeHeaderView_MY7 titleViewH];
    
    [self.titleView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.right.offset(0);
        make.height.equalTo(@(titleViewH));
    }];

}


- (void)addIndex
{
    MWCache.lastMaleNewerAlertTime = [GCModuleService serverTimestamp];
    int32_t currentIndex = MWCache.lastMaleTimeIndex;
    if (currentIndex < 2) {
        currentIndex += 1;
        MWCache.lastMaleTimeIndex = currentIndex;
    }
}

- (BOOL)isShowMaleAlert
{
    int32_t index = MWCache.lastMaleTimeIndex;
    NSArray *timeList = @[@(10),@(30),@(120)];
    // 时间秒
    int32_t spaceTime = 0;
    if (index > 2) {
        spaceTime = 120;
    }else{
        spaceTime = [timeList[index] intValue];
    }
   
    spaceTime = spaceTime*60;
    
    if (MWCache.lastMaleNewerAlertTime <= 0) {
       
        [self addIndex];
        return  YES;
    }
    
    
    int64_t timeVal = (MWCache.lastMaleNewerAlertTime - [GCModuleService serverTimestamp])/1000;
    
    if (timeVal > spaceTime) {
        [self addIndex];
        return YES;
    }
    return NO;
    
}


#pragma mark - getter


- (UIView *)configTipsView:(UIView *)container
{
    UIView *tipsView = UIView.new;
    tipsView.backgroundColor = Color(@"#ED1265");
    tipsView.layer.cornerRadius = 8.0f;
    [container addSubview:tipsView];
    
    [tipsView mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.centerX.equalTo(container.mas_centerX);
       // make.centerY.equalTo(container.mas_centerY);
        make.bottom.offset(-20);
        make.left.offset(20);
        make.height.equalTo(@(16));
    }];
    
    UILabel *tipsLabel = UILabel.new;
    tipsLabel.textAlignment = NSTextAlignmentCenter;
    tipsLabel.tag = 101;
    tipsLabel.font = Fnt(10);
    tipsLabel.textColor = [UIColor whiteColor];
    tipsLabel.text = @"免费";
    [tipsView addSubview:tipsLabel];
    
    
    [tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(8);
        make.right.offset(-8);
        make.height.equalTo(@(16));
    }];
    
    
    return tipsView;
}


- (UIView *)titleView
{
    if (!_titleView) {
        _titleView = UIView.new;
        _titleView.backgroundColor = [UIColor clearColor];
        
        UIImageView *titleImgV = UIImageView.new;
//        if([MWCache.user isKai]){
//            titleImgV.image = [UIImage imageNamed:@"home_app_logo2"];
//        }else{
//            titleImgV.image = [UIImage imageNamed:@"home_app_logo"];
//        }
        [_titleView addSubview:titleImgV];
        
        [titleImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
            make.left.offset(16);
        }];
        
        UIButton *searchBtn = UIButton.new;
        [searchBtn setImage:[UIImage imageNamed:@"home_search"] forState:UIControlStateNormal];
        [searchBtn addTarget:self action:@selector(searchClicked) forControlEvents:UIControlEventTouchUpInside];
        [_titleView addSubview:searchBtn];
        
       
        [searchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
            make.right.offset(-16);
            make.height.equalTo(@(30));
            make.width.equalTo(@(70));
        }];
    }
    return _titleView;
}

- (NSArray *)listArray
{
    if (!_listArray) {
        GCGlobalConfigIndexItem *firstItem = GCGlobalConfigIndexItem.new;
        GCGlobalConfigIndexItem *secItem = GCGlobalConfigIndexItem.new;
        
        if (MWCache.user.isFemale) {
            firstItem.itemId = GCHomeHeaderEnterTypeTask;
            firstItem.iconName = @"home_header_task_female";
            secItem.itemId = GCHomeHeaderEnterTypeShare;
            secItem.iconName = @"home_header_share";

            _listArray = @[firstItem];
            
        }else{
            firstItem.itemId = GCHomeHeaderEnterTypeVideo;
            secItem.itemId = GCHomeHeaderEnterTypeTask;
            firstItem.iconName = @"home_header_video";
            secItem.iconName = @"home_header_task";
            
            _listArray = @[firstItem,secItem];
        }
        
    }
    return _listArray;
}

- (QX9_GCHomeTVWallView_MY7 *)tvWallView
{
    if (!_tvWallView) {
        _tvWallView = [[QX9_GCHomeTVWallView_MY7 alloc] init];
        _tvWallView.backgroundColor = [UIColor clearColor];
        [self addSubview:_tvWallView];
        
       // CGFloat tvWallH = [QX9_GCHomeHeaderView_MY7 tvWallHeight];
        //_tvWallView.frame = CGRectMake(0, 0, Screen_H, tvWallH);
        CGFloat height = [QX9_GCHomeHeaderView_MY7 tvWallHeight];
        [_tvWallView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.opView.mas_bottom);
            make.left.right.offset(0);
            make.height.equalTo(@(height));
        }];
        
        
    }
    return _tvWallView;
}


- (UIView *)opView
{
    if (!_opView) {
        _opView = UIView.new;
        _opView.backgroundColor = [UIColor clearColor];
    }
    return _opView;
}

- (void)requestFreeCardInfo
{
    // 女用户不处理
    if(MWCache.user.isFemale) {
        return;
    }
    
   // WeakSelf(self)
    [[[GCApi.api makeDataClass:QX9_GCFreeCardModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        QX9_GCFreeCardModel_MY7 *model = [QX9_GCFreeCardModel_MY7 yy_modelWithJSON:response.responseObject];
        
        if (!model) {
            return;
        }
        
        if ([model hasFreeVideoCard]) {
            self.leftTipsView.hidden = NO;
        }
        
        if([model hasFreeVoiceCard]){
           // self.rightTipsView.hidden = YES;
           
        }
        if (![model hasFreeVideoCard] && [model hasFreeVoiceCard]) {
            
            self.hiddenFreeVideoTag = YES;
        }
        
        if ([self isShowMaleAlert] && (model.hasFreeChatCard || model.hasFreeVideoCard)) {
//            [QX9_GCMaleNewerAlertView_MY7 showAlertWithModel:model handler:^(NSInteger index) {
//                
//            }];
        }
        
       
    }] requestFreeCardInfo];
}


- (void)confgiTvWallData:(BOOL)hiddenTV
{
    !_tvWallHandler ?: _tvWallHandler(hiddenTV);
}

#pragma mark - actions
- (void)tapActions:(UITapGestureRecognizer *)tap
{
    NSInteger index = tap.view.tag - 999;
    
    GCGlobalConfigIndexItem *item = self.listArray[index];
    
    
    
    switch (item.itemId) {
        case GCHomeHeaderEnterTypeVideo:
        {
            
        }
            break;
            
        case GCHomeHeaderEnterTypeVoice:{

        }
            break;
            
        case GCHomeHeaderEnterTypeShare:{
           
        }
            break;
            
        default:
            break;
    }
    
}


#pragma mark - 布局
+ (CGFloat)imgWidth
{
    CGFloat offsetX = 16;
    CGFloat containerW = Screen_W - offsetX*2 - 12;
    
    CGFloat leftWidth = 0.5*(containerW);
    return leftWidth;
}
+ (CGFloat)imgH
{
   
    
    CGFloat leftWidth = [self imgWidth];
    float rate = 0.56;
    CGFloat height = rate*leftWidth;
    return height;
}


+ (CGFloat)titleViewH
{
    return 50;
}

+ (CGFloat)opH
{
    CGFloat topofsetY = 5;
    CGFloat bottomOffsetY = 5;
    
    CGFloat imgH = [self imgH];
    CGFloat height = topofsetY+bottomOffsetY+imgH;
    return height;
}


+ (CGFloat)tvWallHeight
{
    return [QX9_GCHomeTVWallView_MY7 tvWallH] + 0;
}



- (CGFloat)headerViewH:(BOOL)hiddenTv
{
    CGFloat titleViewH = [QX9_GCHomeHeaderView_MY7 titleViewH];
    CGFloat opH = [QX9_GCHomeHeaderView_MY7 opH];
    CGFloat tvWallH = [QX9_GCHomeHeaderView_MY7 tvWallHeight];
    CGFloat tvWallViewH = hiddenTv ? 0 : tvWallH+10;
    return titleViewH;
}


- (void)reloadFreeCardData
{
    if (self.hiddenFreeVideoTag) {
        return;
    }
    [self requestCopyFreeCardInfo];
}


- (void)requestCopyFreeCardInfo
{
    // 女用户不处理
    if(MWCache.user.isFemale) {
        return;
    }
    
   // WeakSelf(self)
    [[[GCApi.api makeDataClass:QX9_GCFreeCardModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        QX9_GCFreeCardModel_MY7 *model = [QX9_GCFreeCardModel_MY7 yy_modelWithJSON:response.responseObject];
        
        if (!model) {
            return;
        }
        
        if ([model hasFreeVideoCard]) {
            self.leftTipsView.hidden = NO;
        }
        
        if([model hasFreeVoiceCard]){
           // self.rightTipsView.hidden = YES;
           
        }
        if (![model hasFreeVideoCard] && [model hasFreeVoiceCard]) {
            
            self.hiddenFreeVideoTag = YES;
        }
        
        
       
    }] requestFreeCardInfo];
}


#pragma mark - actions

-(void)searchClicked
{
    !_searchHandler ?: _searchHandler();
}

@end
