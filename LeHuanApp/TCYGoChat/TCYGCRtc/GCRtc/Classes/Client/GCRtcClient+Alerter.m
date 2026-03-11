//
//  GCRtcClient+Alerter.m
//  GCRtc
//
//  Created by alfie on 2022/7/7.
//

#import "GCRtcClient+Alerter.h"
#import "GCRtcClient+Extension.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"

@implementation GCRtcClient (Alerter)

#pragma mark - 违规弹窗
- (void)alertIllegally {
    [MWAlerter hideAlerterId:GCAlerterId_RtcIllegallyTip];
//    NSString *msg = [NSString stringWithFormat:@"当前通话涉嫌违规，已被系统中断，请遵守《%@用户管理规范》，保持绿色健康交友。",kAppName];
    NSString *redStr = [NSString stringWithFormat:@"《%@用户管理规范》",kAppName];
    NSString *msg = [NSString stringWithFormat:@"当前通话涉嫌违规，已被系统中断，请遵守%@，保持绿色健康交友。",redStr];

    NSMutableAttributedString *attr = [[NSMutableAttributedString alloc] initWithString:msg];
    attr.yy_font = GCFont_Regular(14);
    attr.yy_color = GCColor_Text1;
    attr.yy_alignment = NSTextAlignmentCenter;
    [attr yy_setTextHighlightRange:[msg rangeOfString:redStr] color:GCColor_Main backgroundColor:nil tapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
        UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserRule]];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        
    }];
    YYLabel *lb = YYLabel.new;
    lb.numberOfLines = 0;
    lb.preferredMaxLayoutWidth = Screen_W - 153;
    lb.attributedText = attr;
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"您已违规" msg:lb leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:nil hideWhenTouchOutside:NO];
    maker.alerterId = GCAlerterId_RtcIllegallyEnd;
    maker.style.titleFont = GCFont_Semibold(22);
    maker.style.title_space_msg = 16;
    maker.style.rightCornerRadius = 10;
    maker.style.margin = UIEdgeInsetsMake(100, 67, 100, 67);
    maker.style.contentMargin = UIEdgeInsetsMake(26, 26, 16, 26);
    maker.style.btn_W = Screen_W - 93*2;
    maker.superView = GoChat.currentVc.view;
    [MWAlerter alertMaker:maker];
}


#pragma mark - 对方不在线
- (void)alertRemoteOffline:(int64_t)remoteUserId {
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"对方不在线" msg:@"哎呀，她下线啦，可以私信给TA哦！" leftTitle:@"搭讪" leftAction:^(MWAlerter *alerter) {
        [GCIMModuleService likeUser:remoteUserId];
        // 隐藏视频推荐弹窗
//        [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
    } rightTitle:@"去私信" rightAction:^(MWAlerter *alerter) {
        UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithConversationId:remoteUserId type:(GCConversationTypeChat)];
        [GoChat.currentVc.navigationController pushViewController:chatVc animated:YES];
        // 隐藏视频推荐弹窗
//        [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
    } hideWhenTouchOutside:NO];
    maker.superView = GoChat.window;
    [MWAlerter alertMaker:maker];
}


#pragma mark - 对方忙线
- (void)alertRemoteBusy:(int64_t)remoteUserId {
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"拨打失败" msg:@"对方忙线中，点击私信可以与她对话哦！" leftTitle:@"搭讪" leftAction:^(MWAlerter *alerter) {
        [GCIMModuleService likeUser:remoteUserId];
        // 隐藏视频推荐弹窗
//        [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
    } rightTitle:@"去私信" rightAction:^(MWAlerter *alerter) {
        UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithConversationId:remoteUserId type:(GCConversationTypeChat)];
        [GoChat.currentVc.navigationController pushViewController:chatVc animated:YES];
        // 隐藏视频推荐弹窗
//        [MWAlerter hideAlerterId:GCAlerterId_RecommendVideo];
    } hideWhenTouchOutside:NO];
    maker.superView = GoChat.window;
    [MWAlerter alertMaker:maker];
}


#pragma mark - 余额不足弹窗
- (void)alertBalanceNotEnoughWithFrontPage:(NSString *)frontPage isFake:(BOOL)isFake entrance:(GCRtcEntrance)entrance {
    GCBalanceAlerterEntrance alertEntrance = (entrance == GCRtcEntranceVideoRecommend || entrance == GCRtcEntranceVideoRecommendSecretly) ? GCBalanceAlerterEntranceVideoRecommend : GCBalanceAlerterEntranceNone;
    
    [MWAlerter alertBalanceNotEnough:alertEntrance isFake:isFake userInfo:nil completion:^(BOOL isSuccess, NSString * _Nullable error) {
        // 如果是视频推荐弹窗发起，充值成功后点击继续视频按钮后，需要返回到上个页面
        //        if (error) return;
        //        if (self.vm.entrance != GCRtcEntranceVideoRecommend) return;

    }];
}


// 这个弹框主要针对视屏聊天界面，余额不足
- (void)fake_alertBalanceNotEnoughWithFrontPage:(NSString *)frontPage isFake:(BOOL)isFake completion:(void(^_Nullable)(BOOL isSuccess, NSString *_Nullable error))completion{
    GCBalanceAlerterEntrance alertEntrance = GCBalanceAlerterEntrance_NotEnough;

    [MWAlerter alertBalanceNotEnough:alertEntrance isFake:isFake userInfo:nil completion:completion];
}




@end
