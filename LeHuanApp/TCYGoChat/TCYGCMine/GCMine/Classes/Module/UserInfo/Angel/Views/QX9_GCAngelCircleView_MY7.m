//
//  QX9_GCAngelCircleView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/10.
//

#import "QX9_GCAngelCircleView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCAngelAlertView_MY7.h"
#import "TCYGCApi+Mine.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCAngelCircleView_MY7 ()
@property (nonatomic, strong)UIImageView *circleImg;
@property (nonatomic, strong)UIImageView *tagImg;
@property (nonatomic, strong)UIImageView *guardianImg; // 守护者

@property (nonatomic ,strong) GCUserDetailModel *detail;
// 毛玻璃效果
@property (strong,nonatomic)UIVisualEffectView *visualEffectView;

@end

@implementation QX9_GCAngelCircleView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        
        [self setupView];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showAlert)];
        [self addGestureRecognizer:tap];
        
        
    }
    return self;
}

- (void)setupView{
    self.backgroundColor = UIColor.clearColor;
    
    CGFloat bgH = 84;
    CGFloat bgW = 98;
    
    CGFloat rateH = bgH/254.0f;
   // CGFloat rateW = bgW/296.0f;
    
    self.frame = CGRectMake(0, 0, bgW, bgH);
    
    [self addSubview:self.guardianImg];
    [self addSubview:self.circleImg];
    
    [self addSubview:self.tagImg];
    
    UIView *container = self;
    [self.circleImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_centerY);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(bgH));
        make.width.equalTo(@(bgW));
    }];
    
    CGFloat imgCentY = 130*rateH;
    CGFloat imgH = 170 *rateH;
    
    self.guardianImg.layer.cornerRadius = imgH/2.0f;
    
    [self.guardianImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(container.mas_top).offset(imgCentY);
        make.centerX.equalTo(container.mas_centerX);
        make.height.width.equalTo(@(imgH));
    }];
    
    CGFloat tagImgOffsetY = 180*rateH;
    [self.tagImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(container.mas_top).offset(tagImgOffsetY);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(24));
        make.width.equalTo(@(70));
    }];
    
    self.tagImg.image = [GCMineModuleService imageNamed:@"angel_guard_ta"];
    
}

//- (void)updateData:(BOOL)hasAngel withImgUrl:(NSString *)url
//{
//    self.guardianImg.image = [GCMineModuleService imageNamed:@"angel_none"];
//    self.tagImg.image = [GCMineModuleService imageNamed:@"angel_guard_ta"];
//   // self.tagImg.hidden = YES;
//}

#pragma mark - getter

- (UIImageView *)circleImg
{
    if(!_circleImg){
        _circleImg = UIImageView.new;
        _circleImg.image = [GCMineModuleService imageNamed:@"angel_circle"];
    }
    return _circleImg;
}

- (UIImageView *)tagImg
{
    if(!_tagImg){
        _tagImg = UIImageView.new;
        
    }
    return _tagImg;
}

- (UIImageView *)guardianImg
{
    if(!_guardianImg){
        _guardianImg = UIImageView.new;
        _guardianImg.clipsToBounds = YES;
        _guardianImg.backgroundColor = UIColor.whiteColor;
        _guardianImg.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _guardianImg;
}

#pragma mark - 弹窗显示

- (void)showAlert
{
   
    if(MWCache.user.userId == self.detail.user.userId){
        [self showAngleAlertCoin:0];
        return;
    }
    
    [[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            
        if(response.isSuccess){
            int64_t coin = [response.data[@"coin"] longLongValue];
            [self showAngleAlertCoin:coin];
        }
        
    }]guardAngelGet:self.detail.user.userId] ;
    
   
}

- (void)showAngleAlertCoin:(int64_t)coin
{
//    男用户已有守护，女用户点击去守护则不需要弹窗
    if(MWCache.user.isFemale && (MWCache.user.userId != self.detail.user.userId) && (self.detail.angel.user.userId != MWCache.user.userId) && (self.detail.angel.user.userId>0) ){
        return;
    }
    
    GCAngleAlertViewType type = self.detail.angel.have ? GCAngleAlertViewType_Guardian:GCAngleAlertViewType_None;
    
    QX9_GCAngelAlertView_MY7 *contentView = [[QX9_GCAngelAlertView_MY7 alloc] initWithType:type];
    [contentView updateView:_detail coin:coin];
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
   // maker.level
   // maker.observeKeyboardEnable = ;
    [maker style].cornerRadius = 0;
   // [contentView becomeFirstRes];
    
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
       
    };
    contentView.enterHandler = ^(int64_t userId) {
        
        if(MWCache.user.userId == self.detail.user.userId){
            UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:userId type:GCConversationTypeChat];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }else{
            UIViewController *vc = [GCIMModuleService getChatViewControllerFromGuardAngelWithConversationId:userId];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
       
        
        [weakalerter hide];
    };
    
}

- (void)updateView:(GCUserDetailModel *)userModel
{
    _detail = userModel;
    
    if(_detail.angel.have){
        if (userModel.angel.blur) {
            //        毛玻璃
            [self.visualEffectView removeFromSuperview];
            
            self.visualEffectView =  [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:10]];
            self.visualEffectView.frame =CGRectMake(0,0,_guardianImg.width,_guardianImg.height);
//            self.visualEffectView.con
            [self.visualEffectView roundCornerRadius:_guardianImg.width/2 borderWidth:0 borderColor:nil];
            [_guardianImg insertSubview:_visualEffectView atIndex:0];
        }else{
            [_visualEffectView removeFromSuperview];
        }
    }
    
    if(_detail.angel && _detail.angel.hide){
        self.hidden = YES;
    }else{
        self.hidden = NO;
        
        if(MWCache.user.userId == userModel.user.userId) {
            self.hidden = NO;
        }else{
            self.hidden = userModel.privacy.hideGuardAngel;
        }
       
    }
    
    self.hidden = NO;
    
    if(_detail.angel.have){
        [self.guardianImg sd_setImageWithURL:[NSURL URLWithString:[_detail.angel.user.avatar gc_imageUrlWithQuality:40]]];
        self.tagImg.image = [GCMineModuleService imageNamed:@"angel_guard"];
       
    }else{
        self.guardianImg.image = [GCMineModuleService imageNamed:@"angel_none"];
        self.tagImg.image = [GCMineModuleService imageNamed:@"angel_guard_ta"];
    }
    
}

@end
