//
//  GCModuleProxy.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCModuleProxy.h"
#import "GCModuleService.h"
#import "GCApi+Mine.h"

@implementation GCModuleProxy

#pragma mark - MWToastDelegate
/// 即将展示Toast，在这里拦截进行统一处理
+ (void)toast:(MWToast *)toast contentView:(UIView *)contentView willShowInSuperView:(UIView *)superView {
    contentView.viewLevel = GCViewLevel_Toast;
}

/// 返回自定义的默认Hud样式，如果不设置，默认为系统转圈样式
+ (UIView *)customToastForHud {
    MOAnimationView *animationView = [[MOAnimationView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
    animationView.userInteractionEnabled = NO;
    [animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
    [animationView makeContentModel:UIViewContentModeScaleAspectFill];
    [animationView makeAnimationWithName:@"loading" subdirectory:@"Assets" bundle:GCModuleService.assetsBundle];
    [animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
    return animationView;
}

/// 返回默认动画方式
+ (MWToastAnimationOption)animationOptionForToastType:(MWToastType)type {
    return MWToastAnimationOptionCenter;
}

/// 返回默认背景颜色，建议：黑色
+ (UIColor *)backgroundColorForToastType:(MWToastType)type {
    switch (type) {
        case MWToastTypeHud:
            return nil;//UIColor.grayColor;

        default:
            return GCColor_Background;
    }
}

/// 返回默认字体，建议：14
+ (UIFont *)fontForToastType:(MWToastType)type {
    return GCFont_Regular(14);
}

/// 返回默认字体颜色，建议：白色
+ (UIColor *)textColorForToastType:(MWToastType)type {
    return GCColor_Text1;
}

/// 返回圆角
+ (CGFloat)cornerRadiusForToastType:(MWToastType)type {
    return 16.0;
}

/// 返回是否开启交互，建议：false
+ (BOOL)userInteractionEnabledForToastType:(MWToastType)type {
    return NO;
}


#pragma mark - MWPageStateMakerDelegate
+ (MWPageStateMaker *)makerForPageState:(MWPageState)state {
    MWPageStateMaker *maker = MWPageStateMaker.new.titleColor(GCColorFromString(@"DBDBDD")).font(GCFont_Regular(14));
    switch (state) {
            
        case MWPageStateLoading: {
            MOAnimationView *animationView = [[MOAnimationView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
            animationView.userInteractionEnabled = NO;
            [animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
            [animationView makeContentModel:UIViewContentModeScaleAspectFill];
            [animationView makeAnimationWithName:@"loading" subdirectory:@"Assets" bundle:GCModuleService.assetsBundle];
            [animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
            return maker.loadingView(animationView);
        }
            
        case MWPageStateEmptyData: {
            return maker.title(@"暂无内容~").image([GCModuleService imageNamed:@"pagestate_empty"]).btnTitleColor(UIColor.whiteColor).btnTitleFont(GCFont_Regular(16)).btnBackgroundColor(GCColor_Main).btnCornerRadius(10).btnSize(CGSizeMake(157, 44)).title_space_btn(60);
        }
            
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            return maker.title(@"网络连接失败").btnTitle(@"立即刷新").btnTitleColor(UIColor.whiteColor).btnTitleFont(GCFont_Regular(16)).btnBackgroundColor(GCColor_Main).btnCornerRadius(10).btnSize(CGSizeMake(157, 44)).image([GCModuleService imageNamed:@"unNetwork_icon"]).title_space_btn(60);
            
        case MWPageStateNotFound:
            return maker.title(@"该内容已不可见").image([GCModuleService imageNamed:@"pagestate_empty"]);

        case MWPageStateFailed:
            return maker.title(@"加载出错了，请重试").btnTitle(@"重新加载").btnTitleColor(UIColor.whiteColor).btnTitleFont(GCFont_Regular(16)).btnBackgroundColor(GCColor_Main).btnCornerRadius(10).btnSize(CGSizeMake(157, 44)).image([GCModuleService imageNamed:@"unNetwork_icon"]).title_space_btn(60);

        default:
            return nil;
    }
}

/// 返回网络请求是否成功
+ (BOOL)isNetworkSuccessForPageStateCode:(NSInteger)code userInfo:(NSDictionary *)userInfo {
    return code == GCResponseCodeSuccess;
}

/// 返回当前网络是否可用
+ (BOOL)networkUnreachableForPageState {
    return GCModuleService.isNetWorkReachable;
}

/// 返回当前是否需要登录
//+ (BOOL)needsLoginForPageStateCode:(NSInteger)code userInfo:(NSDictionary *)userInfo;


#pragma mark - MWAlerterDelegate
/// 在这个统一配置Style样式
+ (void)makeDefaultAlerterStyle:(MWAlerterStyle *)style forAlerterType:(MWAlerterType)alerterType {
    // 通用配置
    style.backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.6];
    style.contentBackgroundColor = UIColor.whiteColor;
    style.headerOffset = CGPointMake(0, 16);
    if (style.dismissBtnStyle != MWAlerterDismissBtnStyleDisable) {
        style.dismissImage = [GCModuleService imageNamed:@"icon_delete_x_gray"];
    }
    switch (alerterType) {
            // 自定义弹窗
        case MWAlerterTypeCustom:
            if (style.alerterOption == MWAlerterOptionCenter) {
                style.margin = UIEdgeInsetsMake(100, 60.5, 100, 60.5);
            }
            break;
            
            // 配置中间通用弹窗
        case MWAlerterTypeCenterNormal: {
            style.margin = UIEdgeInsetsMake(100, 67.5, 100, 67.5);
            style.cornerRadius = 16.0;
            style.titleColor = GCColor_Text1;
            style.titleFont = GCFont_Semibold(22);
            style.msgColor = GCColor_Text4;
            style.msgFont = GCFont_Regular(14);
            style.contentMargin = UIEdgeInsetsMake(26, 26, 26, 26);
            style.title_space_msg = 16.0;
            style.btn_H = 44.0;
            style.btn_space = 10;
            style.leftBackgroundColor = GCColor_Line;
            style.leftTitleColor = GCColor_Text1;
            style.leftTitleFont = GCFont_Regular(16);
            style.rightBackgroundColor = GCColor_Main;
            style.rightTitleColor = UIColor.whiteColor;
            style.rightTitleFont = GCFont_Regular(16);
            style.leftCornerRadius = style.rightCornerRadius = 10;
        }
            break;
            
            // 配置底部通用弹窗
        case MWAlerterTypeBottomNormal: {
            style.itemMargin = UIEdgeInsetsMake(0, 0, 35, 0);
            style.titleAlignment = style.msgAlignment = NSTextAlignmentLeft;
            style.cornerRadius = 16.0;
            style.titleColor = GCColor_Text1;
            style.titleFont = GCFont_Semibold(22);
            style.msgColor = GCColor_Text4;
            style.msgFont = GCFont_Regular(14);
            style.contentMargin = UIEdgeInsetsMake(20, 20, SafeArea_H > 0 ? 10 + SafeArea_H : 20, 20);
            style.title_space_msg = 5;
            style.btn_H = 44.0;
            style.btn_space = 12;
            style.btn_top = 0;
            style.leftBackgroundColor = GCColor_Line;
            style.leftTitleColor = GCColor_Text1;
            style.rightBackgroundColor = GCColor_Main;
            style.rightTitleColor = UIColor.whiteColor;
            style.leftTitleFont = style.rightTitleFont = GCFont_Regular(16);
            style.leftCornerRadius = style.rightCornerRadius = 10;
        }
            break;
            
            // 配置底部弹窗
        case MWAlerterTypeBottomSheet:
        case MWAlerterTypeBottomItem: {
            style.cornerRadius = 16.0;
            style.margin = UIEdgeInsetsMake(100, 0, 0, 0);
            style.contentMargin = UIEdgeInsetsMake(22, 16, SafeArea_H + 10, 16);
            style.leftCornerRadius = style.rightCornerRadius = 8.0;
            style.titleColor = GCColor_Text4;
            style.titleFont = GCFont_Regular(14);
            style.msgColor = GCColor_Text4;
            style.msgFont = GCFont_Regular(14);
            style.btn_H = 30.0;
            style.btn_top = 0;
            style.leftBackgroundColor = GCColor_Line;
            style.leftTitleColor = GCColor_Text3;
            style.leftTitleFont = GCFont_Regular(14);
            style.rightBackgroundColor = GCColor_Main;
            style.rightTitleColor = UIColor.whiteColor;
            style.rightTitleFont = GCFont_Regular(14);
            style.item_H = 52.0;
            style.itemMargin = UIEdgeInsetsMake(13, 0, 13, 0);
            style.itemColor = GCColor_Text1;
            style.itemFont = GCFont_Regular(16);
            style.bottomBtn_H = 50.0;
            style.bottomBtnCornerRadius = 10.0;
            style.bottomTitle = @"取消";
            style.bottomBackgroundColor = GCColor_Background;
            style.bottomTitleColor = GCColor_Text1;
            style.bottomTitleFont = GCFont_Regular(16);
        }
            break;
            
        default:
            break;
    }
}

/// 即将弹出弹窗，可以在这里拦截Style进行统一处理逻辑
+ (void)willAlertMaker:(MWAlerterMaker *)maker {
    if (maker.hideLevel == 0 && maker.level < GCAlerterLevel_Banned) {
        maker.hideLevel = GCAlerterLevel_NeedsLogin;
    }
}

/// 设置弹窗的默认父视图，如果不实现，默认父视图为window
+ (UIView *)defaultSuperViewForAlertMaker:(MWAlerterMaker *)maker {
    if (maker.level > 0) {
        // 优先级比较高的，加在window上
        return UIApplication.sharedApplication.delegate.window;
    }
    UIViewController *vc = UIApplication.sharedApplication.delegate.window.rootViewController;
    while (vc.presentedViewController && !vc.presentedViewController.isBeingDismissed && ![vc isKindOfClass:UIAlertController.class]) {
        vc = vc.presentedViewController;
    }
    return vc.view;
}


#pragma mark - AFBrowserLoaderDelegate
/// 统一在视频即将播放前进行拦截，控制是否播放，如果视频本身是不播放的，则无效
+ (BOOL)shouldPlayVideo:(AFBrowserVideoItem *)item playerView:(AFPlayerView *)playerView {
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return NO;
    AFPlayerPauseAllReason reason = AFPlayerView.pauseAllReason;
    // 静音的情况，不考虑音视频
    if (item.muteOption != AFPlayerMuteOptionNever) {
        return reason == AFPlayerPauseAllReasonNone || reason == AFPlayerPauseAllReasonByOther;
    }
    // 音视频通话页面的播放器，特殊处理
    if (playerView.playerId == GCPlayerId_RtcCall) return GCRtcModuleService.callStatus < GCCallStatusCalling;
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) return NO;
    
    
    return !reason;
}

/// 统一在视频即将全局恢复播放前进行拦截，控制是否恢复播放
+ (BOOL)shouldResumeVideo:(AFBrowserVideoItem *)item playerView:(AFPlayerView *)playerView {
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return NO;
    AFPlayerPauseAllReason reason = AFPlayerView.pauseAllReason;
    // 静音的情况，不考虑音视频
    if (item.muteOption != AFPlayerMuteOptionNever) {
        return reason == AFPlayerPauseAllReasonNone || reason == AFPlayerPauseAllReasonByOther;
    }
    return !reason;
}

/// 统一在视频即将全局暂停前进行拦截，控制是否暂停
+ (BOOL)shouldPauseVideo:(AFBrowserVideoItem *)item playerView:(AFPlayerView *)playerView {
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateActive) return YES;
    AFPlayerPauseAllReason reason = AFPlayerView.pauseAllReason;
    // 静音的情况，音视频也不暂停
    if (item.muteOption != AFPlayerMuteOptionNever) {
        return reason != AFPlayerPauseAllReasonByOther;
    }
    return YES;
}

/// 自定义预加载视频
+ (void)preloadingVideo:(NSString *)videoUrl {
    [GoChat.downloadService preloadingVideo:videoUrl];
}
     
/// 自定义加载视频
+ (void)loadVideo:(NSString *)videoUrl progress:(void (^)(NSProgress *))progress completion:(void (^)(NSString *url, NSError *error))completion {
    [GoChat.downloadService loadingVideo:videoUrl progress:nil completion:completion];
}

/// 获取自定义下载视频的路径
+ (NSString *)filePathWithVideoUrl:(NSString *)url {
    return [MWDownloadGroup filePathForUrl:url];
}


#pragma mark - iap delegate

// 支付失败会走这里再次验证，也就是补单操作
+ (void)paySuccessToCheckFromService:(GCIAPManagerModel *)model checkServiceCallBack:(GCCheckServiceCallBack)callback {
    ///服务端请求
    ///
    if (model.type == GCIAPProductType_Nobility) {
        [[self.api makeCompletionHandler:^(MWResponseModel *responseCheck) {
            if (responseCheck.code == GCResponseCodeSuccess || responseCheck.code == GCResponseCodeFailedIAPServiceCheck) {
                if (callback) {
                    callback(YES);
                }
            }
        }] nobleIapVerWithReceiptData:model.receiptString orderNo:model.orderId transactionID:model.transactionID];
    } else {
        //支付校验
        [[self.api makeCompletionHandler:^(MWResponseModel *responseCheck) {
            
            if (responseCheck.code == GCResponseCodeSuccess || responseCheck.code == GCResponseCodeFailedIAPServiceCheck) {
                if (callback) {
                    callback(YES);
                }
            }
        }] iapVerWithReceiptData:model.receiptString orderNo:model.orderId transactionID:model.transactionID];
    }
}




@end
