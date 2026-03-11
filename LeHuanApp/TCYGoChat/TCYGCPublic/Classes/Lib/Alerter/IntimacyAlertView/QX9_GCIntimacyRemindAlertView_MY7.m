//
//  QX9_GCIntimacyRemindAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/29.
//

#import "QX9_GCIntimacyRemindAlertView_MY7.h"
#import "QX9_GCIntimacyLovelyView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"
#import "AttributedStringCommon.h"
#import "GCRtcModuleService.h"
#import "GCApi+Gift.h"

@interface QX9_GCIntimacyRemindAlertView_MY7 ()

@property (nonatomic ,strong)QX9_GCIntimacyLovelyView_MY7 *loveView;
@property (nonatomic ,strong)UILabel *titleLabel;
@property (nonatomic ,strong)UILabel *desLabel;


@property (nonatomic, strong)NSString *bgImgName;
@property (nonatomic, strong)NSString *btnTitle;

@property (nonatomic, strong)QX9_GCIntimacyRemindItem_MY7 *item;



@end

@implementation QX9_GCIntimacyRemindAlertView_MY7


- (instancetype)initWithItem:(QX9_GCIntimacyRemindItem_MY7 *)item
{
    self = [super init];
    if(self){
        _item = item;
        [self configData];
        [self setUpUI];
        
    }
    return self;
}

- (void)configData
{
    switch (self.item.type) {
        case GCSystemContentType_IntimacyAlertFemalIntimacy:
         
            self.bgImgName = @"intimacy_remind_bg0";
            self.btnTitle = @"立即视频";
            break;
        case GCSystemContentType_IntimacyAlertSendGift:
            self.bgImgName = @"intimacy_remind_bg1";
            self.btnTitle = @"立即送礼";
            break;
        case GCSystemContentType_IntimacyAlertChat:
        case GCSystemContentType_IntimacyAlertFreeChat:
            self.bgImgName = @"intimacy_remind_bg1";
            self.btnTitle = @"立即聊天";

            break;
        case GCSystemContentType_IntimacyAlertVideo:
        case GCSystemContentType_IntimacyAlertFreeVideo:
            self.bgImgName = @"intimacy_remind_bg1";
            self.btnTitle = @"立即视频";
            break;
        case GCSystemContentType_IntimacyAlertFreeVoice:
        case GCSystemContentType_IntimacyAlertVoice:
            self.bgImgName = @"intimacy_remind_bg1";
            self.btnTitle = @"立即语音";
            break;
            
        default:
            self.bgImgName = @"intimacy_remind_bg1";
            self.btnTitle = @"立即视频";
            break;
    }
}



- (void)setUpUI
{
 
    CGFloat containerW = 250;
    
    UIView * container = self;
    self.frame = CGRectMake(0, 0, containerW, 100);
    
    
    UIImage *bgImge = [GCModuleService imageNamed:self.bgImgName];
    float rate = 1.17;
    if(bgImge){
        rate = (float)bgImge.size.height/bgImge.size.width;
    }
    CGFloat bgW = containerW;
    CGFloat bgH = bgW*rate;
    
    [container addSubview:self.loveView];
    
    CGFloat loveW = self.loveView.frame.size.width;
    CGFloat loveH = self.loveView.frame.size.height;
    [self.loveView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.equalTo(container.mas_centerX);
        make.width.equalTo(@(loveW));
        make.height.equalTo(@(loveH));
    }];
    
    // 底部背景
    UIImageView *bgImgView = UIImageView.new;
    [container addSubview:bgImgView];
    bgImgView.image = bgImge;
   // bgImgView.layer.cornerRadius = 20;
   // bgImgView.clipsToBounds = YES;
    
    [container sendSubviewToBack:bgImgView];
    [bgImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(loveH/2.0f);
        make.height.equalTo(@(bgH));
        make.width.equalTo(@(bgW));
        make.left.offset(0);
        make.bottom.offset(0);
       
    }];
    [container addSubview:self.titleLabel];
    
    // titile
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.loveView.mas_bottom).offset(10);
        make.centerX.equalTo(container.mas_centerX);
        make.height.equalTo(@(16));
    }];
    self.titleLabel.text = self.item.title;
    
    UIView *lastTopView = self.titleLabel;
    if(self.item.type != GCSystemContentType_IntimacyAlertFemalIntimacy){
        UILabel *awardLabel = UILabel.new;
        awardLabel.text = @"获得奖励";
        awardLabel.textColor = [UIColor colorWithHexString:@"#333333"];
        [container addSubview:awardLabel];
        awardLabel.textAlignment = NSTextAlignmentCenter;
        awardLabel.font = GCFont_Bold(12);
        
        UIImageView *awardImgView = UIImageView.new;
        [awardImgView sd_setImageWithURL:[NSURL URLWithString:self.item.icon ?:@""]];
        [container addSubview:awardImgView];
        
        
        UILabel *awardContentLb = UILabel.new;
        awardContentLb.text = self.item.content ?: @"";
        awardContentLb.textColor = [UIColor colorWithHexString:@"#F4425B"];
        [container addSubview:awardContentLb];
        awardContentLb.textAlignment = NSTextAlignmentCenter;
        awardContentLb.font = GCFont_Bold(12);
        
        [awardLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLabel.mas_bottom).offset(15);
            make.centerX.equalTo(container.mas_centerX);
            make.height.equalTo(@(14));
        }];
        
        [awardImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(awardLabel.mas_bottom).offset(5);
            make.centerX.equalTo(container.mas_centerX);
            make.width.height.equalTo(@(60));
        }];
        
        [awardContentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(awardImgView.mas_bottom).offset(2);
            make.centerX.equalTo(container.mas_centerX);
            make.height.equalTo(@(14));
        }];
        lastTopView = awardContentLb;
    }
    
    // 详细描述
    [container addSubview:self.desLabel];
    
   // self.desLabel.text = _content;
    self.desLabel.attributedText = [AttributedStringCommon textAttributedString:self.item.detail ?:@"" font:GCFont(9) textColor:[UIColor colorWithHexString:@"#333333"] alignment:NSTextAlignmentCenter lineSpace:5];
    
    
    // 底部按钮显示
    UIImageView *btnImgView = UIImageView.new;
    btnImgView.userInteractionEnabled = YES;
    btnImgView.image = [GCModuleService imageNamed:@"intimacy_remind_btn"];
    [container addSubview:btnImgView];
    [btnImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-10);
        make.centerX.equalTo(container.mas_centerX);
    }];
    
    
    
    UIButton *enterBtn = UIButton.new;
    [enterBtn setTitle:self.btnTitle forState:UIControlStateNormal];
    enterBtn.titleLabel.font = GCFont(14);
    [enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [btnImgView addSubview:enterBtn];
    [enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(btnImgView);
    }];
    [enterBtn addTarget:self action:@selector(bottomActions) forControlEvents:UIControlEventTouchUpInside];
    
    // 亲密度隐藏按钮
    if(self.item.type == GCSystemContentType_IntimacyAlertChangeIntimacy){
        btnImgView.hidden = YES;
    }
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(lastTopView.mas_bottom).offset(15);
        make.bottom.equalTo(btnImgView.mas_top).offset(-15);
        make.left.offset(40);
        make.right.offset(-40);
    }];
    
    [container layoutIfNeeded];
    CGFloat height = [container systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = containerW;
    CGRect frame = container.frame;
    frame.size.height = height;
    frame.size.width = width;
    container.frame = frame;
    
    [self updateLoveView];
}


- (void)updateLoveView
{
    [self.loveView updateUIWithMyselfUrl:MWCache.user.avatar otherUrl:self.item.target_avatar];
}

- (void)bottomActions
{
    switch (self.item.type) {
        case GCSystemContentType_IntimacyAlertFemalIntimacy:
        case GCSystemContentType_IntimacyAlertVideo:
        case GCSystemContentType_IntimacyAlertFreeVideo:
            [GCRtcModuleService startCallWithType:(GCCallTypeVideo) remoteUserId:self.item.target_id entrance:(GCRtcEntranceChatBar) rtcInfo:nil completion:^(MWResponseModel *response) {
                if (response.isSuccess) {
                }
            }];
            break;
            
        case GCSystemContentType_IntimacyAlertFreeVoice:
        case GCSystemContentType_IntimacyAlertVoice:
            
            [GCRtcModuleService startCallWithType:(GCCallTypeAudio) remoteUserId:self.item.target_id entrance:(GCRtcEntranceChatBar) rtcInfo:nil completion:^(MWResponseModel *response) {
                if (response.isSuccess) {
                }
            }];
            
            break;
            
        case GCSystemContentType_IntimacyAlertSendGift:
            
            [self requestSendGift:self.item.gift];
            
            break;
            
        default:{
            
            if([GoChat.currentVc isKindOfClass:NSClassFromString(@"QX9_GCChatViewController_MY7")]){
                return;
            }
            UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:self.item.target_id type:GCConversationTypeChat];
            [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        }
            
            break;
    }
    
   
    [self hiddenAlertView];
   
   // !_btnHandler ?: _btnHandler();
}

- (void)hiddenAlertView
{
    [MWAlerter hideAlerterId:GCAlerterId_IntimacyRemindAlert];
}


-(void)requestSendGift:(GCGiftModel *)giftModel
{
    if(!giftModel) return;
    
    GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:giftModel count:1 conversationId:self.item.target_id conversationType:GCConversationTypeChat userIds:@[@(self.item.target_id)]];
    reqModel.bagType = giftModel.bagType;
   
    
    WeakSelf(self);
    [[[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeSuccessHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(@"发送成功");
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] sendGiftWithReqModel:reqModel];
}


#pragma mark - getter


- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = [UIColor colorWithHexString:@"#F44185"];
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.font = GCFont(10);
        _desLabel.textAlignment = NSTextAlignmentCenter;
        _desLabel.textColor = [UIColor colorWithHexString:@"#333333"];
        _desLabel.numberOfLines = 0;
    }
    return _desLabel;
}

- (QX9_GCIntimacyLovelyView_MY7 *)loveView
{
    if(!_loveView){
        _loveView = [[QX9_GCIntimacyLovelyView_MY7 alloc] init];
    }
    return _loveView;
}


/// 隐藏键盘
+ (void)_hiddenKeyBoard {
    UIWindow *keyWindow = [self getKeyWindow];
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wundeclared-selector"
    if ([keyWindow respondsToSelector:@selector(firstResponder)]) {
        UIView *firstResponder = [keyWindow performSelector:@selector(firstResponder)];
        [firstResponder resignFirstResponder];
    }
#pragma clang diagnostic pop
}

//获取KeyWindow
+ (UIWindow *)getKeyWindow {
    if (@available(iOS 13.0, *)) {
        for (UIWindowScene* windowScene in [UIApplication sharedApplication].connectedScenes) {
            if (windowScene.activationState == UISceneActivationStateForegroundActive) {
                for (UIWindow *window in windowScene.windows) {
                    if (window.isKeyWindow) {
                        return window;
                        break;
                    }
                }
            }
        }
    }
    else {
        return [UIApplication sharedApplication].keyWindow;
    }
    return nil;
}


+ (void)showRemindIntimacyView:(QX9_GCIntimacyRemindItem_MY7 *)item
{
    [self _hiddenKeyBoard];
    QX9_GCIntimacyRemindAlertView_MY7 * alertV = [[QX9_GCIntimacyRemindAlertView_MY7 alloc] initWithItem:item];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];


    maker.alerterId = GCAlerterId_IntimacyRemindAlert;
    
    
    MWAlerter *alert = [MWAlerter alertMaker:maker];
   
    
    // 关闭
//    WeakSelf(alert);
//    [alertV setBtnHandler:^{
//        StrongSelf(alert);
//       // !handler ?: handler();
//        [alert hide];
//    }];
}


//+ (QX9_GCIntimacyRemindItem_MY7 *)testItem
//{
//    QX9_GCIntimacyRemindItem_MY7 *test = QX9_GCIntimacyRemindItem_MY7.new;
//    test.target_id = 101320;
//    test.user_avatar = @"https://oss.mowanggz.com/user/icon/male_02.png";
//    test.target_avatar = @"https://qianxun-guangzhou.oss-cn-guangzhou.aliyuncs.com/common/6034CA8A53A4CD31AA8B69BB9EB4AC2F.jpg";
//    test.user_id = 101320;
//    test.type = 33;
//    test.title = @"解锁“互相熟悉”";
//    test.icon = @"https://qianxun-guangzhou.oss-cn-guangzhou.aliyuncs.com//image/z2vkhufq8zb0dya7rgr8b00wc20i1om6a.png";
//    test.content = @"我的奖励";
//    test.detail = @"送礼、私聊、拨打视频电话，可以让你们的关系更进一步哦！";
//
//    return test;
//}

@end
