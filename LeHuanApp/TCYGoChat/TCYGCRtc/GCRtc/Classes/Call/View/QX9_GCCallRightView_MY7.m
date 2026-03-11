//
//  QX9_GCCallRightView_MY7.m
//  GCRtc
//
//  Created by Apple on 2023/7/8.
//

#import "QX9_GCCallRightView_MY7.h"
#import "UIButton+Extension.h"
#import "GCUserModel.h"
#import "MWCache+Memory.h"
#import <GCPublic/GCDataSource.h>
#import "UIView+LampExtension.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "QX9_GCWishH5View_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCApplicationProxy.h"

@interface QX9_GCCallRightView_MY7 ()

@property (nonatomic, strong)UIButton           *giftBtn;

/** 充值按钮 */
@property (nonatomic, strong) UIButton          *rechargeBtn;

/** 充值按钮 */
@property (nonatomic, strong) UIButton          *wishBtn;
@property (nonatomic, strong) UIImageView          *wishf;

@end

@implementation QX9_GCCallRightView_MY7


- (instancetype)init
{
    self = [super init];
    if(self){
        [self initUI];
    }
    return self;
}

- (void)initUI
{
    [self addSubview:self.giftBtn];
    [self addSubview:self.rechargeBtn];
    
    [self.giftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mas_top).equalTo(@(70+20));
        make.centerX.equalTo(self.mas_centerX);
        make.width.equalTo(@(45));
        make.height.equalTo(@(65));
    }];
    
    [self.rechargeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.giftBtn.mas_bottom);
        make.centerX.equalTo(self.mas_centerX);
        make.width.equalTo(@(45));
        make.height.equalTo(@(65));
    }];
    
    if (MWCache.globalConfig.wishOpen) {
        [self addSubview:self.wishBtn];
        [self.wishBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.giftBtn.mas_top);
            make.centerX.equalTo(self.mas_centerX);
            make.width.equalTo(@(45));
            make.height.equalTo(@(65));
        }];
    }
    [self wishredbot];
}

- (void)wishredbot{
    [[[[[self.api makeParameters:@{@"targetId":@(self.userId)}] makeReqOp:(GCReqOp_wish_redbot)] makeSuccessHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            if ([response.data[@"redbot"] boolValue]) {
                if (_wishf) {
                    [_wishf removeFromSuperview];
                }
                _wishf = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"im_chat_chatBar_wish_f"]];
                _wishf.centerX = _wishBtn.centerX;
                _wishf.y = _wishBtn.y-20;
                [_wishBtn addSubview:_wishf];
            }else{
                NSLog(@"wishredbot-没有红点");
            }
        }else{

        }
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(response.msg);
        
    }] SOCKET];
}


#pragma mark - getter


/// 礼物按钮
- (UIButton *)giftBtn {
    if (!_giftBtn) {
        _giftBtn = [[[[UIButton new] makeImage:[GCRtcModuleService imageNamed:@"rtc_gift"]] makeTitle:@"礼物"] makeTitleFont:GCFont_Regular(12)];
        [_giftBtn addTarget:self action:@selector(giftAction) forControlEvents:(UIControlEventTouchUpInside)];
        [_giftBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:5];
        [self addSubview:_giftBtn];
    }
    return _giftBtn;
}

/// 充值按钮
- (UIButton *)rechargeBtn {
    if (!_rechargeBtn) {
        _rechargeBtn = [[[[UIButton new] makeImage:[GCRtcModuleService imageNamed:@"rtc_recharge"]] makeTitle:@"充值"] makeTitleFont:GCFont_Regular(12)];
        [_rechargeBtn addTarget:self action:@selector(rechargeAction) forControlEvents:(UIControlEventTouchUpInside)];
        _rechargeBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        [_rechargeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:5];
       
        [self addSubview:_rechargeBtn];
    }
    return _rechargeBtn;
}

/// 充值按钮
- (UIButton *)wishBtn {
    if (!_wishBtn) {
        _wishBtn = [[[[UIButton new] makeImage:[GCRtcModuleService imageNamed:@"rtc_wish"]] makeTitle:@"心愿单"] makeTitleFont:GCFont_Regular(12)];
        [_wishBtn addTarget:self action:@selector(wishAction) forControlEvents:(UIControlEventTouchUpInside)];
        _wishBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        [_wishBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:5];
       
        [self addSubview:_wishBtn];
    }
    return _wishBtn;
}



#pragma mark - actions

- (void)giftAction
{
    if(self.rightHandler) self.rightHandler(0);
}

- (void)rechargeAction
{
    if(self.rightHandler) self.rightHandler(1);
}

- (void)wishAction
{
    NSInteger wish_tab = 1;
    //打开心愿单
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (!MWCache.globalConfig.wishOpen) {
        MWToast.showMsg(@"心愿功能已下线");
        return;
    }
    NSDictionary *ext = @{@"entranceType":@(4)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:_userId];
    NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeWish uid:self.userId wish_tab:wish_tab];
    if (wishurl.length) {
        [QX9_GCWishH5View_MY7 showWithUrl:wishurl inView:GoChat.currentVc.view];
    }
}

@end
