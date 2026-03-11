//
//  QX9_GCWeiChatView_MY7.m
//  GCMine
//
//  Created by Apple on 2023/5/9.
//

#import "QX9_GCWeiChatView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIView+SDCorner.h"
#import "MWAlerter+Mine.h"
#import "TCYGCApi+Mine.h"
#import "QX9_GCWeChatModel_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCWeiChatLoveAlertView_MY7.h"
#import "QX9_GCInviteSetWeChatAlertView_MY7.h"
#import "QX9_GCEditWeiChatAlertView_MY7.h"
//#import "QX9_GCWeiChatCopyAlertView_MY7.h"
#import "QX9_GCApplyWeiChatAlertView_MY7.h"

@interface QX9_GCWeiChatView_MY7 ()

@property (nonatomic, strong)UIImageView *icon;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)QX9_GCWeChatModel_MY7 *model;
@property (nonatomic, strong)GCUserModel *otherUser;

@property (nonatomic, assign)NSInteger type;

@end

@implementation QX9_GCWeiChatView_MY7

//- (instancetype)initWithFrame:(CGRect)frame
//{
//    self = [super initWithFrame:frame];
//    if(self){
//
//    }
//    return self;
//}

- (instancetype)init
{
    self = [super init];
    if(self){
        [self setupView];
    }
    return self;
}

- (void)setupView
{
   // self.backgroundColor = [UIColor colorWithWhite:1 alpha:0.2];
    self.backgroundColor = UIColor.whiteColor;
    [self addSubview:self.icon];
    [self addSubview:self.titleLabel];
    
    CGFloat topOffsetY = 8;
    CGFloat iconH = 28;
    CGFloat iconLeft = 10;
    
    [self.icon mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo(self.mas_top);
        make.height.width.equalTo(@(iconH));
        make.left.equalTo(@(iconLeft));
        make.centerY.equalTo(self.mas_centerY);
    }];
    
    CGFloat titleLabelWidth = 60;
    CGFloat titleX = 5;
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.icon.mas_centerY);
        make.height.equalTo(@(20));
        make.left.equalTo(self.icon.mas_right).offset(titleX);
        make.width.equalTo(@(titleLabelWidth));
       // make.right.equalTo(self.mas_right).offset(-10);
    }];
    
    CGFloat viewH = iconH +topOffsetY*2;
    CGFloat viewW = iconLeft +iconH +titleX+titleLabelWidth+5;
    
    self.frame = CGRectMake(0, 0, viewW, viewH);
    
    [self viewAnyCorner:UIRectCornerTopLeft |  UIRectCornerBottomLeft Radius:viewH/2.0f borderColor:nil];
    self.titleLabel.text = @"编辑微信";
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(touchAcctions)];
    [self addGestureRecognizer:tap];
}


- (void)requestWeXinInfo
{
    if(_type == GCWeiChatViewType_Mine){
        
        WeakSelf(self);
        [[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeDataClass:QX9_GCWeChatModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            
            if(!response.isSuccess){
                return;
            }
            self.model = response.data;
            
            if(self.model.account){
                self.titleLabel.text = @"查看微信";
            }else{
                self.titleLabel.text = @"编辑微信";
            }
        }]linkGetUserAccount:self.otherUser.userId];
    }else{
        self.titleLabel.text = @"查看微信";
    }
    
}


#pragma mark - getter

- (UIImageView *)icon
{
    if(!_icon){
        _icon = UIImageView.new;
        _icon.image = [GCMineModuleService imageNamed:@"userinfo_weixin"];
        _icon.userInteractionEnabled = YES;
    }
    return _icon;
}

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Regular(14);
       // _titleLabel.textColor = UIColor.whiteColor;
        _titleLabel.textColor = GCColor_Text1;
    }
    return _titleLabel;
}

- (void)touchAcctions
{
    [[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeDataClass:QX9_GCWeChatModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        if(!response.isSuccess){
            return;
        }
        self.model = response.data;
        self.model.otherAvatar = self.otherUser.avatar;
        self.model.meAvatar = MWCache.user.avatar;
        [self showCommonAlert];
        
    }]linkGetUserAccount:self.otherUser.userId];

}

#pragma mark - 弹窗处理

- (void)showCommonAlert
{
    
    if(_type == GCWeiChatViewType_Mine){
        // 我的界面点击编辑弹窗
        [self showEditWeChatAlertView:self.model.account];
        return;
    }
    
    if(self.model.haveSet){
        if(self.model.nowLevel < self.model.needLevel){
            // 没有达到解锁条件
            [self showLovelyAlert:self.model];
        }else{
            // 达到解锁条件
          //  [self showCopyWeChatAlertView:self.model];
            [self showApplyWechatAlert:self.model];
        }
    }else{
        [self showInviteSetWeChatLovelyAlert:self.model];
    }
    
}

- (void)showLovelyAlert:(QX9_GCWeChatModel_MY7 *)model
{
    QX9_GCWeiChatLoveAlertView_MY7 *contentView = [[QX9_GCWeiChatLoveAlertView_MY7 alloc] init];
    contentView.model = model;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
   // maker.observeKeyboardEnable = ;
    [maker style].cornerRadius = 0;
   // [contentView becomeFirstRes];
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
    };
    
    contentView.enterHandler = ^(BOOL phoneAuth) {
        
        
        if(!phoneAuth){
            [self phoneAuthor];
        }else{
            UIViewController *vc = [GCIMModuleService getChatViewControllerFromWeChatWithConversationId:model.targetId];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
        
        [weakalerter hide];
    };
}


- (void)phoneAuthor{
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"您还未完成手机认证" msg:@"完成手机认证才能解锁微信哦~" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
        
    } rightTitle:@"立即前往" rightAction:^(MWAlerter *alerter) {
        //[self dismissViewControllerAnimated:YES completion:nil];
        UIViewController* vc = [GCMineModuleService getPhoneAuthViewController];
        [self.viewController.navigationController pushViewController:vc animated:YES];
        
    } hideWhenTouchOutside:NO];
   // maker.superView = self.view;
    [MWAlerter alertMaker:maker];
}

// 申请发送微信
- (void)showApplyWechatAlert:(QX9_GCWeChatModel_MY7 *)model
{
    QX9_GCApplyWeiChatAlertView_MY7 *contentView = [[QX9_GCApplyWeiChatAlertView_MY7 alloc] init];
    contentView.model = model;
    contentView.tag = 979797;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
   // maker.observeKeyboardEnable = ;
  
    maker.superView = GoChat.currentVc.view;
    
    //[maker style].cornerRadius = 0;
   // [contentView becomeFirstRes];
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
    };
    
    // 申请联系方式
    contentView.enterHandler = ^{
       // [self.viewController.navigationController pushViewController:[GCIMModuleService  getChatViewControllerWithUser:self.otherUser] animated:YES];
        UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:model.targetId type:GCConversationTypeChat];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        [weakalerter hide];
    };
}



- (void)showInviteSetWeChatLovelyAlert:(QX9_GCWeChatModel_MY7 *)model
{
    QX9_GCInviteSetWeChatAlertView_MY7 *contentView = [[QX9_GCInviteSetWeChatAlertView_MY7 alloc] init];
    contentView.model = model;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
   // maker.observeKeyboardEnable = ;
    [maker style].cornerRadius = 0;
   // [contentView becomeFirstRes];

    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];

    };
}


- (void)showEditWeChatAlertView:(NSString *)account
{
    QX9_GCEditWeiChatAlertView_MY7 *contentView = [[QX9_GCEditWeiChatAlertView_MY7 alloc] init];
   
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:NO];
    maker.style.animationDuration = 0;
   // maker.observeKeyboardEnable = ;
    [maker style].cornerRadius = 0;
   // [contentView becomeFirstRes];
    
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
       
    };
    WeakSelf(self)
    contentView.successHandler = ^{
        weakself.titleLabel.text = @"查看微信";
    };
    
    [contentView updateView:account];
}



#pragma mark - public

- (void)uptateOtherUser:(GCUserModel *)model
{
    _otherUser = model;
    
    BOOL isUserSelf = (model.userId == MWCache.user.userId);
    _type = isUserSelf ? GCWeiChatViewType_Mine : GCOnlineLabelViewStyle_Other;
    
    
    [self requestWeXinInfo];
    
}

- (void)showEidtWeChatView
{
    [self touchAcctions];
}

@end
