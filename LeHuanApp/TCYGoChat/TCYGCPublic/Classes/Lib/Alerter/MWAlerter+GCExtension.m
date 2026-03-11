//
//  MWAlerter+GCExtension.m
//  GCPublic
//
//  Created by alfie on 2022/1/22.
//

#import "MWAlerter+GCExtension.h"
#import "MWCache+Disk.h"
#import "QX9_GCGiftAlertView_MY7.h"
#import <AFBrowser/AFBrowserViewController.h>
#import <AFBrowser/AFDownloader.h>
#import "QX9_GCFileTool_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCEditInfoSinglePickerView_MY7.h"
#import "QX9_GCEditInfoProfessionPickerView_MY7.h"
#import "QX9_GCHomeFilterSinglePickerView_MY7.h"
#import "UIButton+Extension.h"
#import "QX9_GCHomeFilterAgePickerView_MY7.h"
#import "QX9_GCHomeFilterHeightPickerView_MY7.h"
#import "QX9_GCHomeFilterHometownPickerview_MY7.h"
#import "QX9_GCHomeFilterLocationPickerview_MY7.h"
#import "QX9_GCTextViewAlertView_MY7.h"

#import "QX9_GCRechangeAlertView_MY7.h"

#import "QX9_GCShareItem_MY7.h"
#import "QX9_GCShareAlertView_MY7.h"

#import <MWThirdShare/MWShareAuthManager.h>
#import <GCPublic/GCDataSource.h>

#import <MWThirdShare/MWShareService.h>
#import <GCPublic/GCModuleService.h>
#import <AFModule/AFTextModule.h>

#import "QX9_GCTaskRedPackageView_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCNewerAlertView_MY7.h"

#import "QX9_GCVideoRecommendAlertView_MY7.h"
#import "QX9_GCOnlineSystemAlertView_MY7.h"
#import "QX9_GCRoamAlertView_MY7.h"
#import "QX9_GCOneKeyAccostAlertView_MY7.h"
#import "QX9_GCFirstChargeAlertView_MY7.h"
#import "UIView+Gradient.h"


//任务红包队列
static dispatch_source_t  taskRedPackageSource = nil;
static dispatch_queue_t taskRedPackageOpQueue = nil;
static NSMutableArray * taskRedPackageArr = nil;

@implementation MWAlerter (GCExtension)

/// 弹出输入框样式
+ (MWAlerterMaker *)alertInputTextView:(void (^)(UITextView *textView))textViewConfiguration title:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(MWAlerterInputTextViewHandler)leftAction rightTitle:(NSString *)rightTitle rightAction:(MWAlerterInputTextViewHandler)rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside {
    UITextView *textView = UITextView.new;
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:title msg:msg leftTitle:leftTitle leftAction:^(MWAlerter *alerter) {
        if (leftAction) leftAction(alerter, textView);
    } rightTitle:rightTitle rightAction:^(MWAlerter *alerter) {
        if (rightAction) rightAction(alerter, textView);
    } hideWhenTouchOutside:hideWhenTouchOutside];
    textView.frame = CGRectMake(0, 0, Screen_W - 67.5*2 - 52, 46);
    textView.backgroundColor = GCColor_Text7;
    textView.module.placeholderLb.text = @"请输入";
    textView.module.placeholderLb.textColor = GCColor_Text5;
//    textView.module.verticalAlignment = AFTextModuleVerticalAlignmentCenter;
    [textView.module.placeholderLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(12);
        make.right.offset(-12);
    }];
    textView.font = textView.module.placeholderLb.font = GCFont_Regular(13);
    textView.textColor = GCColor_Text1;
    [textView roundCornerRadius:10 borderWidth:0 borderColor:nil];
    if (textViewConfiguration) textViewConfiguration(textView);
    MWAlerterSupplementItem *item = [MWAlerterSupplementItem supplementWithContent:textView position:(MWAlerterSupplementPositionBelowMsg) action:nil];
    item.margin = UIEdgeInsetsMake(18, 0, 20, 0);
    maker.observeKeyboardEnable = YES;
    [maker.supplementItems addObject:item];
    return maker;
}

#pragma mark - 弹出日期选择器
+ (instancetype)alertDatePickerTitle:(NSString *)title selectedAction:(MWAlerterSelectedDatePickerHandler)selectedAction {
    UIView *pickerView = UIView.new;
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"完成" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            //            selectedAction(self, pickerView.data);
        }
    } items:UIView.new itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}


#pragma mark - 弹窗送礼物弹窗
+ (instancetype)alertGiftViewWithViewModel:(GCGiftAlertViewModel *)viewModel {
    QX9_GCGiftAlertView_MY7 *giftView = [[QX9_GCGiftAlertView_MY7 alloc] initWithFrame:CGRectZero];
    giftView.viewModel = viewModel;
    return [MWAlerter alertCustomView:giftView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
}


#pragma mark - 性别选择弹窗
+ (instancetype)alertSexPickerWithselectedAction:(MWAlerterSelectedDatePickerHandler)selectedAction{
    return [MWAlerter alertCustomSheetTitle:@"性别" msg:nil leftTitle:nil leftAction:nil rightTitle:nil rightAction:^(MWAlerter *alerter) {
        
    } items:@[@"男",@"女"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        if (selectedAction) {
            NSArray *sexArr = @[@"男",@"女"];
            selectedAction(alerter, sexArr[index]);
        }
    } bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}


#pragma mark - 浏览图片视频时的长按弹窗
+ (instancetype)alertBrowserVc:(AFBrowserViewController *)browserVc itemIndex:(NSInteger)itemIndex title:(NSString *)title actions:(NSArray <MWAlertBrowserAction>*)actions currentConversation:(GCConversation *)currentConversation {
    
    return [MWAlerter alertSheetTitle:title items:actions itemAction:^(MWAlerter *alerter, NSInteger index) {
        
        MWAlertBrowserAction action = actions[index];
        // 保存图片视频
        if (action == MWAlertBrowserAction_Save) {
            AFBrowserItem *item = [browserVc itemAtIndex:itemIndex];
            if (item.type == AFBrowserItemTypeImage) {
                [QX9_GCFileTool_MY7 saveImageToAlbum:item.content completion:^(NSError *error) {
                    MWToast.showMsg(error ? @"保存图片失败" : @"保存图片成功");
                }];
            } else {
                NSString *path;
                if ([item.content containsString:NSHomeDirectory()] || ![NSURL URLWithString:item.content].scheme) {
                    path = item.content;
                } else {
                    path = [MWDownloadGroup filePathForUrl:item.content];
                }
                [QX9_GCFileTool_MY7 saveVideoToAlbum:path completion:^(NSError *error) {
                    MWToast.showMsg(error ? @"保存视频失败" : @"保存视频成功");
                }];
            }
        }
        // 保存视频
        else if (action == MWAlertBrowserAction_SaveVideo) {
            AFBrowserItem *item = [browserVc itemAtIndex:itemIndex];
            NSString *path;
            if ([item.content containsString:NSHomeDirectory()] || ![NSURL URLWithString:item.content].scheme) {
                path = item.content;
            } else {
                path = [MWDownloadGroup filePathForUrl:item.content];
            }
            [QX9_GCFileTool_MY7 saveVideoToAlbum:path completion:^(NSError *error) {
                MWToast.showMsg(error ? @"保存视频失败" : @"保存视频成功");
            }];
        }
        // 发送给好友
        else if (action == MWAlertBrowserAction_SendToFriend) {
            AFBrowserItem *item = [browserVc itemAtIndex:itemIndex];
            GCMessage *msg = item.userInfo;
            [GCIMModuleService forwardMessage:msg.content currentConversation:currentConversation];
        }
        // 举报
        else if (action == MWAlertBrowserAction_Report) {
            AFBrowserItem *item = [browserVc itemAtIndex:itemIndex];
            [GCReportModuleService reportMessagae:item.userInfo completion:nil];
        }
        // 未知
        else {
            NSLog(@"-------------------------- AlertBrowser未知功能:%@ --------------------------", action);
        }
    }];
}


#pragma mark - 首次充值弹窗



#pragma mark - 余额不足弹窗

+ (instancetype)alertFirstRechargeAlertView:(GCRechargeModel *)rechargeModel
{
    QX9_GCFirstChargeAlertView_MY7 * alertV = [[QX9_GCFirstChargeAlertView_MY7 alloc] init];
    alertV.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_FirstRechargeAlert;
    maker.level = GCViewLevel_PushView;
   // [MWAlerter alertMaker:maker];
    //    maker.style.backgroundColor = UIColor.clearColor;
   // maker.superView = GoChat.currentVc.view;
    maker.level = GCAlerterLevel_NoHide;
    
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    [alertV reloadAlertView:rechargeModel];
    
    maker.didHideHandle = ^(MWAlerter *alerter, MWAlerterHideReason reason) {
        
    };
    
    return alert;
}


+ (instancetype)alertBalanceNotEnoughWithFrontPage:(NSString *)frontPage isFake:(BOOL)isFake {
    return [self alertBalanceNotEnoughWithFrontPage:frontPage isFake:isFake completion:nil];
}

/// 余额不足弹窗
+ (instancetype)alertBalanceNotEnough:(GCBalanceAlerterEntrance)entrance isFake:(BOOL)isFake userInfo:(NSDictionary *)userInfo completion:(void(^_Nullable)(BOOL isSuccess, NSString *_Nullable error))completion {
    NSString *frontPage = @"";
    switch (entrance) {
        case GCBalanceAlerterEntranceVideoRecommend:
            frontPage = @"视频推荐弹窗";
            break;
            
        default:
            break;
    }
    return [self alertBalanceNotEnough:entrance frontPage:frontPage isFake:isFake userInfo:nil completion:completion];
}

+ (instancetype)alertBalanceNotEnoughWithFrontPage:(NSString *)frontPage isFake:(BOOL)isFake completion:(void(^)(BOOL isSuccess, NSString *_Nullable error))completion {
    return [self alertBalanceNotEnough:(GCBalanceAlerterEntranceNone) frontPage:frontPage isFake:isFake userInfo:nil completion:completion];
}

/// 余额不足弹窗
+ (instancetype)alertBalanceNotEnough:(GCBalanceAlerterEntrance)entrance frontPage:(NSString *)frontPage isFake:(BOOL)isFake userInfo:(NSDictionary *)userInfo completion:(void(^_Nullable)(BOOL isSuccess, NSString *_Nullable error))completion {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    
    if(MWCache.firstRecharge){
        return [self alertFirstRechargeAlertView:nil];
    }
    
    if (frontPage.length) {
    }
    
    [QX9_GCRechangeAlertView_MY7 getRechangeProductsWithBlk:^(GCRechargeModel * _Nonnull model, BOOL success) {
        
        QX9_GCRechangeAlertView_MY7 * alertV = [[QX9_GCRechangeAlertView_MY7 alloc] initWithTitle:isFake ? @"余额不足" : @"充值金币余额不足" des:isFake ? @"充值金币加赠送金币不足哦~" : @"这边只能使用充值金币哦~" products:model frontPage:frontPage isFake:isFake];
        if (entrance == GCBalanceAlerterEntranceVideoRecommend) {
            alertV.closeBtnTitle = @"继续视频";
        }
        MWAlerterMaker *maker = [MWAlerterMaker alertCustomSheetTitle:nil msg:nil leftTitle:nil leftAction:nil rightTitle:nil rightAction:nil items:alertV itemAction:nil bottomTitle:nil bottomAction:^(MWAlerter *alerter) {
            
        } hideWhenTouchOutside:YES];
        
        maker.style.itemMargin = UIEdgeInsetsZero;
        maker.style.margin = UIEdgeInsetsZero;
        maker.style.contentMargin = UIEdgeInsetsZero;
        maker.style.offset = CGPointMake(0, 0);
        maker.alerterId = GCAlerterId_BalanceNotEnough;
        maker.superView = GoChat.window;
        MWAlerter * alert = [MWAlerter alertMaker:maker];
        
        __weak typeof(alert) weakAlert = alert;
        [alertV setCloseBlk:^{
            if(entrance == GCBalanceAlerterEntrance_NotEnough){
                //关闭rtc
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_CloseVideoChatBalanceNotEnough object:@{@"type":@(GCRechargeUITypeAlert)}];
            }
            [weakAlert hide];
            !completion ?: completion(NO, nil);
        }];
        [alertV setPayReusltBlk:^(BOOL success, NSString * _Nonnull errorMsg) {
            if(success){
                [weakAlert hide];
            }
            if (!success) {
                MWToast.showMsg(errorMsg);
            }
            !completion ?: completion(success, errorMsg);
        }];
    }];
    return nil;
}

+ (instancetype)alertTextViewWithMsg:(NSString *)msg okAction:(void(^)(NSString *text))okAction closeAction:(void(^)(void))closeAction {
    QX9_GCTextViewAlertView_MY7 * view = [[QX9_GCTextViewAlertView_MY7 alloc] initWithMsg:msg];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:view alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    maker.observeKeyboardEnable = YES;
    MWAlerter *alert = [MWAlerter alertMaker:maker];
    __weak typeof(alert) weakalert = alert;
    view.okHandle = ^(NSString * _Nonnull text) {
        if (okAction) okAction(text);
        [weakalert hide];
    };
    view.cancelhandle = ^{
        if (closeAction) closeAction();
        [weakalert hide];
    };
    return alert;
}

+ (instancetype)alertCloseWithTitle:(NSString *)title des:(NSString *)des placeholderImage:(UIImage *)image placeholderMsg:(NSString *)placeMsg closeAction:(void(^)(void))closeAction {
    
    CGFloat bgVW = Screen_W - 2*58;
    
    CGFloat maxTfHeight = 300;
    CGFloat msgH = ceilf([des sizeThatFits:CGSizeMake(bgVW - 26*2, maxTfHeight) font:GCFont_Regular(14) lineBreakMode:NSLineBreakByWordWrapping].height);
    
    CGFloat showTfHeight = 0;
    if (msgH<=maxTfHeight) {
        showTfHeight = msgH;
        
    }else{
        showTfHeight = maxTfHeight;
    }
    
    if (!des.length) {
        showTfHeight = 332 - 66 - 26;
    }
    
    
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, showTfHeight + 66 + 26)];
    bgV.backgroundColor = [UIColor whiteColor];
    
    bgV.layer.cornerRadius = 16;
    bgV.clipsToBounds = YES;
    
    MWAlerter * alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
    
    WeakSelf(alert);
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        !closeAction?:closeAction();
        [alert hide];
    }];
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(20);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(22);
    titleLab.textAlignment = NSTextAlignmentCenter;
    titleLab.text = title;
    [bgV addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(26);
        make.left.offset(15);
        make.right.offset(-15);
        make.height.mas_equalTo(24);
    }];
    
    if (!des.length) {
        
        UIImageView *placeImageV = [UIImageView new];
        placeImageV.image = image;
        [bgV addSubview:placeImageV];
        
        [placeImageV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(titleLab.mas_bottom).offset(16);
            make.centerX.offset(0);
            make.width.height.mas_equalTo(129);
        }];
        
        UILabel *labPlace = [UILabel new];
        labPlace.textColor = GCColor_Text4;
        labPlace.font = GCFont_Regular(14);
        labPlace.text = placeMsg;
        labPlace.textAlignment = NSTextAlignmentCenter;
        [bgV addSubview:labPlace];
        
        [labPlace mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(placeImageV.mas_bottom);
            make.left.offset(26);
            make.right.offset(-26);
        }];
        return alert;
    }
    
    UITextView * desTextView = [UITextView new];
    desTextView.textColor = GCColor_Text1;
    desTextView.font = GCFont_Regular(14);
    desTextView.textAlignment = NSTextAlignmentCenter;
    desTextView.text = des;
    desTextView.selectable = NO;
    desTextView.editable = NO;
    [bgV addSubview:desTextView];
    [desTextView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(66-8);
        make.height.mas_equalTo(showTfHeight+16);//+edge
        make.left.offset(26);
        make.right.offset(-26);
    }];
    
    
    return alert;
    
}


/// 支付结果弹窗
/// @param success 是否成功
/// @param title 标题
/// @param des 描述
/// @param closeAction 点击回调
+ (instancetype)alertPaySuccess:(BOOL)success title:(NSString *)title des:(NSString *)des closeAction:(void(^)(void))closeAction {
    
    CGFloat bgVW = Screen_W - 2*58;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.backgroundColor = [UIColor whiteColor];
    
    bgV.layer.cornerRadius = 16;
    bgV.clipsToBounds = YES;
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
    
    
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(20);
    }];
    
    UIImageView * iconV = [UIImageView new];
    iconV.image = [GCModuleService imageNamed:success?@"paySuccess":@"payFail"];
    [bgV addSubview:iconV];
    [iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(50);
        make.width.height.mas_equalTo(80);
        make.centerX.offset(0);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(22);
    titleLab.textAlignment = NSTextAlignmentCenter;
    titleLab.text = title;
    [bgV addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconV.mas_bottom).offset(16);
        make.left.offset(15);
        make.right.offset(-15);
    }];
    
    UILabel * desLab = [UILabel new];
    desLab.numberOfLines = 0;
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(14);
    desLab.textAlignment = NSTextAlignmentCenter;
    
    [bgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLab.mas_bottom).offset(16);
        make.left.offset(15);
        make.right.offset(-15);
    }];
    desLab.text = des;
    
    
    //按钮
    UIButton * okBtn = [UIButton new];
    [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    okBtn.layer.cornerRadius = 10;
    okBtn.clipsToBounds = YES;
    [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    okBtn.titleLabel.font = GCFont_Regular(16);
    
    [okBtn setTitle:@"我知道了" forState:UIControlStateNormal];
    
    [bgV addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(desLab.mas_bottom).offset(30);
        make.left.offset(36);
        make.right.offset(-36);
        make.bottom.offset(-26);
        make.height.mas_equalTo(50);
    }];
    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    
    MWAlerter * alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    
    WeakSelf(alert);
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        !closeAction?:closeAction();
        [alert hide];
    }];
    
    [okBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        !closeAction?:closeAction();
        [alert hide];
    }];
    
    return alert;
    
}



/// 家族提示弹窗 有右上角关闭
/// @param title 标题
/// @param des 描述
/// @param  cusCenterView 自定义中间视图 , 在 描述视图底下
/// @param sureBtnText 按钮
/// @param closeAction 点击回调
+ (instancetype)alertFamilyWithTitle:(NSString *)title des:(NSString *)des cusCenterView:(UIView *)cusCenterView sureBtnText:(NSString *)sureBtnText closeAction:(void(^)(UIView * cusCenterView))closeAction {
    
    CGFloat bgVW = Screen_W - 2*58;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, bgVW*330/260)];
    bgV.backgroundColor = [UIColor whiteColor];
    
    bgV.layer.cornerRadius = 16;
    bgV.clipsToBounds = YES;
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
    
    
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(20);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(22);
    titleLab.textAlignment = NSTextAlignmentCenter;
    titleLab.text = title;
    [bgV addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.offset(26);
        make.left.offset(15);
        make.right.offset(-15);
    }];
    
    UITextView * desLab = [UITextView new];
    desLab.textColor = GCColor_Text1;
    desLab.font = GCFont_Regular(14);
    desLab.textAlignment = NSTextAlignmentCenter;
    desLab.text = des;
    desLab.editable = NO;
    [bgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLab.mas_bottom).offset(16);
        make.centerX.offset(0);
        make.left.offset(15);
        make.right.offset(-15);
        make.width.mas_equalTo(bgVW - 15*2);
    }];
    
    CGFloat maxTfHeight = 300;
    CGFloat showTfHeight = 0;
    CGSize size = [desLab sizeThatFits:CGSizeMake(bgVW - 15*2, 1000)];
    if (size.height<=maxTfHeight) {
        showTfHeight = size.height;
        desLab.scrollEnabled = NO;    // 不允许滚动
        desLab.showsVerticalScrollIndicator = NO;
        desLab.showsHorizontalScrollIndicator = NO;
    }else{
        showTfHeight = maxTfHeight;
        desLab.scrollEnabled = YES;   // 允许滚动
        desLab.showsVerticalScrollIndicator = YES;
        desLab.showsHorizontalScrollIndicator = NO;
    }
    
    [desLab mas_updateConstraints:^(MASConstraintMaker *make) {
        if (des.length) {
            make.height.mas_equalTo(showTfHeight);
        } else {
            make.height.mas_equalTo(0);
        }
        
    }];
    
    
    if (cusCenterView) {
        [bgV addSubview:cusCenterView];
        [cusCenterView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(desLab.mas_bottom).offset(0);
            make.left.offset(15);
            make.width.mas_equalTo(bgVW - 15*2);
            make.height.mas_equalTo(CGRectGetHeight(cusCenterView.frame));
        }];
    }
    
    //按钮
    UIButton * okBtn = [UIButton new];
    [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    okBtn.layer.cornerRadius = 10;
    okBtn.clipsToBounds = YES;
    [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    okBtn.titleLabel.font = GCFont_Regular(16);
    
    [okBtn setTitle:sureBtnText?:@"我知道了" forState:UIControlStateNormal];
    
    [bgV addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        if (cusCenterView) {
            make.top.equalTo(cusCenterView.mas_bottom).offset(20);
        } else {
            make.top.equalTo(desLab.mas_bottom).offset(20);
        }
        
        make.left.offset(36);
        make.right.offset(-36);
        make.bottom.offset(-26);
        make.height.mas_equalTo(50);
    }];
    
    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    maker.observeKeyboardEnable = YES;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    
    
    WeakSelf(alert);
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        //        !closeAction?:closeAction(cusCenterView);
        [alert hide];
    }];
    
    [okBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        !closeAction?:closeAction(cusCenterView);
        [alert hide];
    }];
    
    return alert;
    
}

#pragma mark -- 首页过滤相关

/**
 *  首页过滤单行pickerview选择器
 *  dataSourceArr：数据源
 *  selectString：pickerview选中的数据
 */
+ (instancetype)alertHomeFilterSinglePickerTitle:(NSString *)title dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction{
    QX9_GCHomeFilterSinglePickerView_MY7 *pickerView = [[QX9_GCHomeFilterSinglePickerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) dataSourceArr:dataSourceArr selectString:selectString];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(alerter, pickerView.selectString);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}
/**
 *  首页过滤年龄选择器
 *  minAge：最小年龄
 *  maxAge：最大年龄
 */
+ (instancetype)alertHomeFilterAgePickerTitle:(NSString *)title minAge:(int)minAge maxAge:(int)maxAge selectedAction:(void(^)(int minAge,int maxAge))selectedAction{
    QX9_GCHomeFilterAgePickerView_MY7 *pickerView = [[QX9_GCHomeFilterAgePickerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) minAge:minAge maxAge:maxAge];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(pickerView.minAge, pickerView.maxAge);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}
/**
 *  首页过滤身高选择器
 *  minHeight：最小身高
 *  maxHeight：最大身高
 */
+ (instancetype)alertHomeFilterHeightPickerTitle:(NSString *)title minHeight:(int)minHeight maxHeight:(int)maxHeight selectedAction:(void(^)(int minHeight,int maxHeight))selectedAction{
    QX9_GCHomeFilterHeightPickerView_MY7 *pickerView = [[QX9_GCHomeFilterHeightPickerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) minHeight:minHeight maxHeight:maxHeight];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(pickerView.minHeight, pickerView.maxHeight);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}
/**
 *  首页过滤家乡选择器
 *  province：默认选中的省份
 *  city：默认选中的城市
 */
+ (instancetype)alertHomeFilterHometownPickerTitle:(NSString *)title province:(NSString *)province city:(NSString *)city selectedAction:(void(^)(NSString * province,NSString * city))selectedAction{
    QX9_GCHomeFilterHometownPickerview_MY7 *pickerView = [[QX9_GCHomeFilterHometownPickerview_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) province:province city:city];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(pickerView.province, pickerView.city);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}
/**
 *  首页过滤所在地选择器
 *  province：默认选中的省份
 *  city：默认选中的城市
 */
+ (instancetype)alertHomeFilterLocationPickerTitle:(NSString *)title province:(NSString *)province city:(NSString *)city selectedAction:(void(^)(NSString * province,NSString * city))selectedAction{
    QX9_GCHomeFilterLocationPickerview_MY7 *pickerView = [[QX9_GCHomeFilterLocationPickerview_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) province:province city:city];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(pickerView.province, pickerView.city);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}

#pragma mark -- 我的-编辑资料相关

+ (instancetype)alertSinglePickerTitle:(NSString *)title rightTitle:(NSString *)rightTitle dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction{
    QX9_GCEditInfoSinglePickerView_MY7 *pickerView = [[QX9_GCEditInfoSinglePickerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) dataSourceArr:dataSourceArr selectString:selectString];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:rightTitle.length ? rightTitle : @"完成" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(alerter, pickerView.selectString);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}


/**
 *  编辑资料单行pickerview选择器
 *  dataSourceArr：数据源
 *  selectString：pickerview选中的数据
 */
+ (instancetype)alertEditInfoSinglePickerTitle:(NSString *)title dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction{
    return [self alertSinglePickerTitle:title rightTitle:nil dataSourceArr:dataSourceArr selectString:selectString selectedAction:selectedAction];
}
/**
 *  编辑资料职业选择器
 *  dataSourceArr：数据源
 *  selectString：pickerview选中的数据
 */
+ (instancetype)alertEditInfoProfessionPickerTitle:(NSString *)title dataSourceArr:(NSMutableArray *)dataSourceArr selectString:(NSString *)selectString selectedAction:(MWAlerterPickerSelectedStringHandler)selectedAction{
    QX9_GCEditInfoProfessionPickerView_MY7 *pickerView = [[QX9_GCEditInfoProfessionPickerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 216) dataSourceArr:dataSourceArr selectString:selectString];
    return [MWAlerter alertCustomSheetTitle:title msg:nil leftTitle:nil leftAction:nil rightTitle:@"完成" rightAction:^(MWAlerter *alerter) {
        if (selectedAction) {
            selectedAction(alerter, pickerView.selectString);
        }
    } items:pickerView itemAction:nil bottomTitle:@"取消" bottomAction:nil hideWhenTouchOutside:YES];
}

/**
 *  编辑资料，上传头像弹窗view
 *  customView: 自定义弹窗view
 *  alertBottomAction:底部按钮事件
 */
+ (instancetype)alertEditInfoHeaderWithCustomView:(UIView *)customView alertBottomAction:(MWAlerterBottomActionHandler)alertBottomAction{
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomSheetTitle:@"请上传本人高清正面靓照" msg:@"五官清晰的招聘，会更受欢迎哦~" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:nil items:customView itemAction:nil bottomTitle:@"知道啦，去上传" bottomAction:^(MWAlerter *alerter) {
        
        if (alertBottomAction) {
            alertBottomAction(alerter);
        }
    } hideWhenTouchOutside:YES];
    maker.style.titleColor = GCColor_Text1;
    maker.style.titleFont = GCFont_Semibold(22);
    maker.style.bottomBackgroundColor = GCColor_Main;
    maker.style.bottomTitleColor = UIColor.whiteColor;
    maker.style.titleAlignment = maker.style.msgAlignment = NSTextAlignmentLeft;
    maker.style.rightBackgroundColor = nil;
    maker.style.rightTitle = [GCModuleService imageNamed:@"icon_delete_x_gray"];
    maker.style.title_space_msg = 10.0;
    maker.style.contentMargin = UIEdgeInsetsMake(30, 26, SafeArea_H + 10, 26);
    return [MWAlerter alertMaker:maker];
}
/**
 *  编辑资料删除照片二次确认
 */
+ (instancetype)alertDelImageCancelAction:(void(^)(void))cancelAction sureAction:(void(^)(void))sureAction{
    return [MWAlerter alertTitle:@"温馨提示" msg:@"确定删除这张图片吗" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
        !cancelAction?:cancelAction();
    } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        !sureAction?:sureAction();
    } hideWhenTouchOutside:YES];
}
#pragma mark -- 通过弹窗（主标题、副标题、左按钮、右按钮）
/*!
 * @brief 构造方法：通用按钮弹窗
 * @note  支持显示一个或两个按钮，左右按钮样式不同
 *
 * @param title 标题，支持NSString，NSAttributeString，UIView
 * @param msg   副标题，支持NSString，NSAttributeString，UIView
 * @param leftTitle   左边按钮标题，支持NSString，NSAttributeString
 * @param leftAction  点击左边按钮回调，默认隐藏弹窗
 * @param rightTitle  右边按钮标题，支持NSString，NSAttributeString
 * @param rightAction 点击右边按钮回调，默认隐藏弹窗
 * @param hideWhenTouchOutside 点击弹窗以外的范围是否隐藏弹窗
 */
+ (instancetype)alertCommonTitle:(id)title msg:(id)msg leftTitle:(NSString *)leftTitle leftAction:(void(^)(void))leftAction rightTitle:(NSString *)rightTitle rightAction:(void(^)(void))rightAction hideWhenTouchOutside:(BOOL)hideWhenTouchOutside{
    return [MWAlerter alertTitle:title msg:msg leftTitle:leftTitle leftAction:^(MWAlerter *alerter) {
        !leftAction ?: leftAction();
    } rightTitle:rightTitle rightAction:^(MWAlerter *alerter) {
        !rightAction ?: rightAction();
    } hideWhenTouchOutside:hideWhenTouchOutside];
}

/// 分享底部弹窗
+ (instancetype)alertShareWithItem:(QX9_GCShareItem_MY7 *)shareItem {
    
    QX9_GCShareAlertView_MY7 * alertV = [[QX9_GCShareAlertView_MY7 alloc] init];
    if (shareItem.shareType == GCShareContentTypeApp) {
        [alertV attachData:shareItem];
    }
    alertV.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:YES];
    //    maker.style.backgroundColor = UIColor.clearColor;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    //分享链接地址
    NSString * shareUrl = nil;
    GCShareTokenType tokenType = GCShareTokenTypeNone;
    switch (shareItem.shareType) {
        case GCShareContentTypeMoment: {
            shareUrl = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeMoment];
            tokenType = GCShareTokenTypeMoment;
        }
            break;
        case GCShareContentTypeFamily: {
            shareUrl = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeFamily];
            tokenType = GCShareTokenTypeFamily;
        }
            break;
        case GCShareContentTypeUser: {
            shareUrl = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeUser];
            tokenType = GCShareTokenTypeUser;
        }
            break;
        case GCShareContentTypeApp: {
            shareUrl = shareItem.contentUrl;
        }
            break;
            
            
        default:
            break;
    }
    
    [alertV setCloseBlk:^{
        [alert hide];
    }];
    WeakSelf(alertV);
    [alertV setShareBlk:^(GCShareActionType type) {
        
        //判断是否安装了微信
        BOOL isInstallWX = [MWShareService isWXAppInstalled];
        if ((type == GCShareActionTypeCycle || type == GCShareActionTypeWechatFriend) && !isInstallWX) {
            
            MWToast.showMsg(@"未安装微信");
            return;
            
        }
        if (shareItem.shareType == GCShareContentTypeApp) {
            
            UIImage *image = [weakalertV getShareImageForCover];
            
            MWShareImageObject *imageObj = [MWShareImageObject shareObjectWithTitle:shareItem.title descr:shareItem.des thumImage:image];
            
            imageObj.shareImage = image;
            
            MWShareMessageObject *messageObj = [MWShareMessageObject messageObjectWithMediaObject:imageObj];
            
            MWSharePlatformType platform = type == GCShareActionTypeCycle ? MWSharePlatformType_WechatTimeLine : MWSharePlatformType_WechatSession;
            [[MWShareAuthManager defaultManager]
             shareToPlatform:platform messageObject:messageObj currentViewController:[GoChat currentVc] success:^(id  _Nonnull response) {
                
                MWToast.showMsg(@"分享成功");
                
            } failure:^(NSError * _Nonnull error) {
                
                MWToast.showMsg(@"分享失败");
            }];
            
        }else {
            MWToast * hud =  MWToast.showHud();
            [[[GCApi new] makeCompletionHandler:^(MWResponseModel *response) {
                
                if (response.isSuccess) {//暂时先这样处理，后面统一处理
                    NSDictionary *dic = response.data;
                    NSString * token = dic[@"token"];
                    switch (type) {
                        case GCShareActionTypeCycle:
                        {
                            //朋友圈
                            [[SDWebImagePrefetcher sharedImagePrefetcher] prefetchURLs:@[[NSURL URLWithString:shareItem.iconUrl]] progress:^(NSUInteger noOfFinishedUrls, NSUInteger noOfTotalUrls) {
                                
                            } completed:^(NSUInteger noOfFinishedUrls, NSUInteger noOfSkippedUrls) {
                                NSString *key = [[SDWebImageManager sharedManager] cacheKeyForURL:[NSURL URLWithString:shareItem.iconUrl]];
                                UIImage *image = [[[SDImageCache sharedImageCache] imageFromCacheForKey:key] imageByResizeToSize:CGSizeMake(50, 50)];
                                
                                [hud hide];
                                
                                NSString * webpageUrl = nil;
                    
                                webpageUrl =  [NSString stringWithFormat:@"%@%@",shareUrl,token];
                                MWShareWebpageObject *shareObj = [MWShareWebpageObject shareObjectWithTitle:shareItem.title descr:shareItem.des thumImage:image];
                                MWShareMessageObject *messageObj = [MWShareMessageObject messageObjectWithMediaObject:shareObj];
                                
                                shareObj.webpageUrl = webpageUrl;
                                
                                
                                [[MWShareAuthManager defaultManager]
                                 shareToPlatform:MWSharePlatformType_WechatTimeLine messageObject:messageObj currentViewController:[GoChat currentVc] success:^(id  _Nonnull response) {
                                    
                                    MWToast.showMsg(@"分享成功");
                                    
                                } failure:^(NSError * _Nonnull error) {
                                    
                                    MWToast.showMsg(@"分享失败");
                                }];
                                
                            }];
                            
                        }
                            break;
                        case GCShareActionTypeWechatFriend:
                        {
                            //好友
                            [[SDWebImagePrefetcher sharedImagePrefetcher] prefetchURLs:@[[NSURL URLWithString:shareItem.iconUrl]] progress:^(NSUInteger noOfFinishedUrls, NSUInteger noOfTotalUrls) {
                                
                            } completed:^(NSUInteger noOfFinishedUrls, NSUInteger noOfSkippedUrls) {
                                NSString *key = [[SDWebImageManager sharedManager] cacheKeyForURL:[NSURL URLWithString:shareItem.iconUrl]];
                                UIImage *image = [[[SDImageCache sharedImageCache] imageFromCacheForKey:key] imageByResizeToSize:CGSizeMake(50, 50)];
                                
                                NSString * webpageUrl = nil;
                                if (shareItem.shareType == GCShareContentTypeApp) {
                                    webpageUrl = [NSString stringWithFormat:@"%@",shareUrl];
                                    image = [[UIImage imageNamed:@"AppIcon"] imageByResizeToSize:CGSizeMake(50, 50)];
                                } else {
                                    webpageUrl =  [NSString stringWithFormat:@"%@%@",shareUrl,token];
                                }
                                
                                [hud hide];
                                MWShareWebpageObject *shareObj = [MWShareWebpageObject shareObjectWithTitle:shareItem.title descr:shareItem.des thumImage:image];
                                MWShareMessageObject *messageObj = [MWShareMessageObject messageObjectWithMediaObject:shareObj];
                                
                                shareObj.webpageUrl = webpageUrl;
                                
                                [[MWShareAuthManager defaultManager]
                                 shareToPlatform:MWSharePlatformType_WechatSession messageObject:messageObj currentViewController:[GoChat currentVc] success:^(id  _Nonnull response) {
                                    
                                    MWToast.showMsg(@"分享成功");
                                    
                                } failure:^(NSError * _Nonnull error) {
                                    
                                    
                                }];
                                
                            }];
                        }
                            break;
                            
                        default:
                            break;
                            
                    }
                }else {
                    MWToast.showMsg(@"分享失败");
                }
                
            }] getShareTokenWithId:shareItem.contentId shareTokenType:tokenType];
            
            [alert hide];
        }
    }];
    
    return alert;
}

#pragma mark - 版本升级弹窗
/*
 * 版本更新弹窗
 */

+ (instancetype)alertVersionWithType:(GCVersionAlertType)type title:(NSString *)title des:(NSString *)des actionBlk:(void(^)(NSInteger index))actionBlk closeBlk:(void(^)(void))closeBlk{
    // 背景
    CGFloat bgVW = 250;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.backgroundColor = [UIColor clearColor];
    
    
    //头部
    UIImageView * topImgV = [UIImageView new];
    topImgV.image = [GCModuleService imageNamed:@"alert_update_top"];
    [bgV addSubview:topImgV];
    [topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.center.offset(0);
        make.top.offset(0);
        make.centerX.equalTo(bgV.mas_centerX);
        make.height.width.equalTo(@(140));
    }];
    
    // 渐变背景
    UIImageView * containerBg = [UIImageView new];
    UIColor *color1 = [UIColor colorWithHexString:@"#FF91E5"];
    UIColor *color2 = [UIColor colorWithHexString:@"#FFFFFF"];
    
   
    [bgV addSubview:containerBg];
    /*
    [containerBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgV.mas_top).offset(30);
        make.left.right.bottom.offset(0);
    }];*/
    containerBg.layer.cornerRadius = 20;
    containerBg.clipsToBounds = YES;
    [containerBg setupGradientViewUpDownWithColors:@[color1,color2]];
    [bgV sendSubviewToBack:containerBg];
    
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"alert_close"] forState:UIControlStateNormal];
    
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-20);
        make.top.equalTo(containerBg).offset(28);
        make.width.height.mas_equalTo(26);
    }];
    
    
    UITextView *contentTxt = [[UITextView alloc]initWithFrame:CGRectMake(20, 60, bgVW-40, 60)];
    contentTxt.scrollEnabled = YES;
    contentTxt.editable = NO;
    contentTxt.backgroundColor = [UIColor clearColor];
    contentTxt.selectable = NO;
    contentTxt.textColor = [UIColor colorWithHexString:@"#1A1823"];
    contentTxt.font = GCFont_Regular(14);
    contentTxt.text = des;
    [bgV addSubview:contentTxt];
    
    [contentTxt sizeToFit];
    
    CGFloat contentViewHeight = contentTxt.frame.size.height;
    if (contentViewHeight > UIScreen.mainScreen.bounds.size.height*0.5) {
        contentViewHeight = UIScreen.mainScreen.bounds.size.height*0.5;
    }
    
    [contentTxt mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topImgV.mas_bottom).offset(16);
        make.left.offset(20);
        make.right.offset(-20);
        make.height.equalTo(@(contentViewHeight));
    }];
    

    [containerBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgV.mas_top).offset(30);
        make.left.right.bottom.offset(0);
    }];
    
    /*
    
    UILabel * desLab = [UILabel new];
    desLab.numberOfLines = 0;
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(14);
    desLab.textAlignment = NSTextAlignmentLeft;
    desLab.text = des;
    [bgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(containerBg.mas_bottom).offset(20);
        make.left.offset(26);
        make.right.offset(-26);
    }];
    [desLab setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    */
    
    
    NSArray * itemArr = nil;
    switch (type) {
        case  GCVersionAlertTypeUpdate : //升级
        {
            itemArr = @[@"立即更新"];
            
        }
            break;
        case  GCVersionAlertTypeForceUpdate : //强制升级
        {
            itemArr = @[@"立即更新"];
            closeBtn.hidden = YES;
            
        }
            break;
            
        default:
            break;
    }
    
    
    
    UIButton * preBtn = nil;
    NSMutableArray * actionBtnArr = [NSMutableArray array];
    int i = 0;
    
    for (NSString * btnStr in itemArr) {
        UIButton * okBtn = [UIButton new];
        [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        okBtn.layer.cornerRadius = 10;
        okBtn.clipsToBounds = YES;
        [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        okBtn.titleLabel.font = GCFont_Regular(16);
        
        [okBtn setTitle:btnStr forState:UIControlStateNormal];
        okBtn.tag = i;
        if (i == 0) {
            //第一个 红底 白字
            [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        } else {
            [okBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
            [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
        }
        
        [bgV addSubview:okBtn];
        [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            if (preBtn) {
                make.top.equalTo(preBtn.mas_bottom).offset(10);
            } else {
                make.top.equalTo(contentTxt.mas_bottom).offset(33);
            }
            make.left.offset(22);
            make.right.offset(-22);
            make.height.mas_equalTo(50);
            
            if (i == itemArr.count - 1) {
                make.bottom.offset(-22);
            }
        }];
        
        
        [actionBtnArr addObject:okBtn];
        preBtn = okBtn;
        i ++;
    }
    
    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:bgV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    maker.level = GCAlerterLevel_VersionUpdate;// 非强更弹窗优先级
    maker.alerterId = GCAlerterId_VersionUpdate;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    WeakSelf(alert);
    for (UIButton * actionBtn in actionBtnArr) {
        [actionBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(alert);
            !actionBlk?:actionBlk(actionBtn.tag);
            if (type != GCVersionAlertTypeForceUpdate) {
                [alert hide];
            }
        }];
    }
    
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        !closeBlk?:closeBlk();
        [alert hide];
    }];
    
    
    return alert;
}

#pragma mark - 定位弹窗
+ (instancetype)alertLocation{
    // 定位弹窗
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"定位服务开启" msg:@"我们需要您的位置信息才能继续提供服务，请授权我们获取位置信息" leftTitle:@"取消" leftAction:nil rightTitle:@"打开定位" rightAction:^(MWAlerter *alerter) {
        [GCModuleService openAppSetting];
    } hideWhenTouchOutside:YES];
    maker.level = GCAlerterLevel_RequestPermission;//
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    return alert;
}

#pragma mark- 任务红包
// 任务红包奖励 任务名 奖励
+ (void)taskRedPackageAlertWithTaskName:(NSString *)taskName reward:(NSString *)reward finishTime:(int64_t)finishTime {
    
    static BOOL isShowRed = NO;
    if (!taskRedPackageArr) {
        taskRedPackageArr = [NSMutableArray array];
    }
    
    if (!taskRedPackageSource) {
        taskRedPackageOpQueue = dispatch_queue_create("redPackage", nil);
        taskRedPackageSource = dispatch_source_create(DISPATCH_SOURCE_TYPE_DATA_ADD, 0, 0, taskRedPackageOpQueue);;
        
        
        dispatch_source_set_event_handler(taskRedPackageSource,^{
            dispatch_async(dispatch_get_main_queue(), ^{
                UIViewController * rootVc = [UIApplication sharedApplication].keyWindow.rootViewController;
                if (![rootVc isKindOfClass:[UITabBarController class]] || isShowRed) {
                    
                    //                    NSLog(@"非主tab");
                } else {
                    
                    while (taskRedPackageArr.count && !isShowRed) {
                        
                        
                        isShowRed = YES;
                        
                        NSDictionary * dic = [taskRedPackageArr firstObject];
                        
                        [taskRedPackageArr removeObjectAtIndex:0];
                        QX9_GCTaskRedPackageView_MY7 * cusView = [QX9_GCTaskRedPackageView_MY7 new];
                        [cusView setTaskName:dic[@"taskName"] reward:dic[@"reward"]];
                        //                        MWAlerter * alert = [MWAlerter alertCustomView:cusView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
                        
                        MWAlerterMaker *alertMaker = [MWAlerterMaker alertCustomView:cusView alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
                        alertMaker.level = GCAlerterLevel_RedAward;
                        MWAlerter * alert = [MWAlerter alertMaker:alertMaker];
                        
                        [cusView setCloseBlk:^{
                            
                            [alert hide];
                            
                            isShowRed = NO;
                            dispatch_source_merge_data(taskRedPackageSource, 1);
                        }];
                        
                        //隐藏键盘
                        [GoChat.currentVc.view endEditing:YES];
                        
                    }
                }
            });
            
        });
        
        dispatch_resume(taskRedPackageSource);
    }
    
    if (taskRedPackageArr.count) {
        //判断是否当前用户
        NSDictionary * dic = [taskRedPackageArr firstObject];
        if (MWCache.user.userId != [dic[@"currUserId"] longLongValue]) {
            [taskRedPackageArr removeAllObjects];
        }
    }
    
    [taskRedPackageArr addObject:@{@"taskName":taskName,@"reward":reward ,@"currUserId":@(MWCache.user.userId)}];
    dispatch_source_merge_data(taskRedPackageSource, 1);
}

/// 显示任务红包领取
+ (void)showTaskRedPackageAlert {
    if (taskRedPackageSource) {
        dispatch_source_merge_data(taskRedPackageSource, 1);
    }
    
}

#pragma mark - 新人弹窗

/// 分享新人弹窗
+ (instancetype)alertNewerView {
    
    QX9_GCNewerAlertView_MY7 * alertV = [[QX9_GCNewerAlertView_MY7 alloc] init];
    alertV.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:NO];
    //    maker.style.backgroundColor = UIColor.clearColor;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    alertV.hiddenBlock = ^{
        [alert hide];
    };
    
    return alert;
}

#pragma mark - 视频推荐弹窗

/// 视频推荐
+ (instancetype)alertVideoRecommendView:(GCVideoRecUserModel *)videoRecUserModel {
    
    QX9_GCVideoRecommendAlertView_MY7 * alertV = [[QX9_GCVideoRecommendAlertView_MY7 alloc] init];
    alertV.videoUserModel = videoRecUserModel;

    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    //    maker.style.backgroundColor = UIColor.clearColor;
    maker.alerterId = GCAlerterId_RecommendVideo;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    return alert;
}

#pragma mark - 在线系统公告弹窗

/// 在线公告弹窗
+ (instancetype)alertOnlineSystemViewWithTitle:(NSString *)title
                                           msg:(NSString *)msg
                                      duration:(int32_t)duration {
    
    QX9_GCOnlineSystemAlertView_MY7 * alertV = [[QX9_GCOnlineSystemAlertView_MY7 alloc] initWithTitle:title msg:msg duration:duration];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    //    maker.style.backgroundColor = UIColor.clearColor;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    alertV.closeAction = ^{
        [alert hide];
    };
   
    return alert;
}

#pragma mark - 漫游协议弹窗
/// 在线公告弹窗
+ (instancetype)alertRoamProtocolView {
    
    QX9_GCRoamAlertView_MY7 * alertV = [[QX9_GCRoamAlertView_MY7 alloc] init];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    //    maker.style.backgroundColor = UIColor.clearColor;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
//    alertV.closeAction = ^{
//        [alert hide];
//    };
    alertV.closeAction = ^(NSInteger index) {
        [alert hide];
    };
   
    return alert;
}

#pragma mark 一键搭讪
+ (void)showOneKeyAccostAlert
{
    if([MWCache.user isFemale]){
        return;
    }
    
//    BOOL show = MWCache.oneKeyAccostAlert;
//
//    if(show) return;
//
//    // 注册时间 > 3天不显示
//    if(ServerTimestamp - MWCache.user.registerTime > 3*24*60*60*1000){
//        return;
//    }
    
    [[[GCApi.new makeDataClass:QX9_GCOneKeyAccostModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        if(!response.isSuccess){
            return;
        }
        QX9_GCOneKeyAccostModel_MY7 *model = (QX9_GCOneKeyAccostModel_MY7 *)response.data;
        if(!model.once){
            return;
        }
        
        if(model.user.count <= 0){
            return;
        }
        QX9_GCOneKeyAccostAlertView_MY7 * alertV = [[QX9_GCOneKeyAccostAlertView_MY7 alloc] initWithModel:model];

        MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
        maker.alerterId = GCAlerterId_OneKeyAccostAlert;
        [MWAlerter alertMaker:maker];
       // MWCache.oneKeyAccostAlert = YES;
        
    }]getOneKeyAccostList] ;
    

}

@end
