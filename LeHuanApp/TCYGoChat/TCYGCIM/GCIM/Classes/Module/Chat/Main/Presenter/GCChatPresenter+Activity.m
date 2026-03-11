//
//  GCChatPresenter+Activity.m
//  GCIM
//
//  Created by alfie on 2022/3/29.
//

#import "GCChatPresenter+Activity.h"
#import "QX9_GCChatActivityAwardFloatView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/QX9_GCActivityViewController_MY7.h>
#import <objc/runtime.h>

@interface GCChatPresenter (Activity)
/* 当前是否有获奖飘屏正在展示 */
@property(nonatomic,assign)BOOL isShowing;
@end

static const char isShowingKey;
@implementation GCChatPresenter (Activity)

#pragma mark - 增加属性
-(void)setIsShowing:(BOOL)isShowing{
    objc_setAssociatedObject(self, &isShowingKey, [NSNumber numberWithBool:isShowing], OBJC_ASSOCIATION_ASSIGN);
}
-(BOOL)isShowing{
    return [objc_getAssociatedObject(self,  &isShowingKey) boolValue];
}
#pragma mark - 点击活动
- (void)didSelectedActivityAction:(QX9_GCChatActivityModel_MY7 *)activity {
    if (!self.chatVm.conversation.family || self.chatVm.conversation.family.familyId != MWCache.user.family.familyId) {
        MWToast.showMsg(@"暂时无法在他人家族内参与活动，快去自己家族内参与活动吧");
        return;
    }
    WeakSelf(self);
    [[[[self.api makeDataClass:GCChatFamilyPrestigeModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        GCChatFamilyPrestigeModel *model = (GCChatFamilyPrestigeModel *)response.data;
        BOOL isSuccess = model.level < activity.requiredFamilyLevel ? NO : YES;
        
        if (model.level < activity.requiredFamilyLevel) {
            MWToast.show(@"你当前家族威望等级还不够哦，签到和家族内送礼都可以提高威望值，每日在家族内送出的首个礼物还可提高双倍威望值哦！");
            return;
        }
        weakself.chatBar.chatBarStatus = GCChatBarStatusNormal;
        //活动跳转，地址取 activity.jumpUrl
        [weakself showActivityWebViewWithUrl:activity.jumpUrl familyId:weakself.chatVm.conversation.family.familyId];
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
    }] getFamilyPrestige:self.chatVm.conversation.family.familyId];
}

#pragma mark - 展示活动webview页面
-(void)showActivityWebViewWithUrl:(NSString *)webUrl familyId:(int64_t)familyId{
    QX9_GCActivityViewController_MY7 *vc = [QX9_GCActivityViewController_MY7 new];
    vc.webUrl = webUrl;
    vc.familyId = familyId;
    /*
    vc.providesPresentationContextTransitionStyle = YES;
    vc.definesPresentationContext = YES;
    [vc setModalPresentationStyle:UIModalPresentationOverCurrentContext];
     [self.viewController presentViewController:vc animated:YES completion:nil]
     */
    GCNavigationController *nav = [[GCNavigationController alloc] initWithRootViewController:vc];
    nav.providesPresentationContextTransitionStyle = YES;
    nav.definesPresentationContext = YES;
    nav.modalPresentationStyle = UIModalPresentationOverCurrentContext;
    nav.view.backgroundColor = UIColor.clearColor;
    [self.viewController presentViewController:nav animated:YES completion:nil];
}


#pragma mark - GCChatActivityFloatViewDelegate 点击浮窗
/// 点击浮窗
- (void)floatView:(QX9_GCChatActivityFloatView_MY7 *)floatView didSelectedActivityAtIndex:(NSInteger)index {
    GCLog(@"index = %ld", index);
    if (index >= self.chatVm.activitys.items.count) {
        return;
    }
    [self didSelectedActivityAction:self.chatVm.activitys.items[index]];
}


#pragma mark - 获取活动数据
/// 获取浮窗活动数据
- (void)getActivityData {
    if (self.chatVm.activitys.isUpdateSuccess) return;
    WeakSelf(self);
    [[[[self.api makeDataClass:GCChatActivityListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        GCChatActivityListModel *model = (GCChatActivityListModel *)response.data;
        weakself.chatVm.activitys = model;
        weakself.chatVm.activitys.isUpdateSuccess = YES;
        NSArray *urls = [model.items valueForKeyPath:@"pic"];
        if (urls.count > 0) {
            weakself.activityFloatView.dataSource = [NSMutableArray arrayWithArray:urls];
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] getFamilyActivityList:GCActivityJumpTypeNone];
}

/// 获取Chatbar更多面板的活动数据
- (void)getChatBarActivities {
    if (self.chatVm.chatBarModel.isUpdateSuccess) return;
    __weak typeof(self) weakSelf = self;
    [[[[self.api makeDataClass:QX9_GCChatActivityModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        
        weakSelf.chatVm.chatBarModel.isUpdateSuccess = YES;
        [weakSelf.chatVm updateChatBarMoreItems:response.data];
        
    }] makeDataKeyPath:@"data.items"] getFamilyActivityList:GCActivityJumpTypeActivity];
}


#pragma mark - 收到飘屏活动通知
- (void)didReceivedGlobalNoticeMsg:(NSNotification *)notification {
    if (self.chatVm.conversation.type != GCConversationTypeGroupChat) return;
    GCMessage *msg = notification.object;
    GCActivityGlobalNoticeMessageContent *content = msg.content;
    // 全服通知或属于当前会话通知，才加入队列
    if (content.isGlobal || msg.conversationId == self.chatVm.conversation.conversationId) {
        // 添加到队列
        [self.chatVm.globalNotices addObject:msg];
        // 弹窗逻辑...
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self showAwardView];
        });
        
    }
}

// 展示活动奖励飘屏
-(void)showAwardView{

    if (self.chatVm.globalNotices.count > 0 && !self.isShowing) {
        self.isShowing = YES;
        QX9_GCChatActivityAwardFloatView_MY7 *awardView = QX9_GCChatActivityAwardFloatView_MY7.new;
        awardView.frame = CGRectMake((Screen_W - 267)/2.0, NaviBar_H - 24, 267, 31);
        [awardView setAwardTextWithModel:self.chatVm.globalNotices.firstObject];
        MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:awardView alertOption:(MWAlerterOptionTop) hideWhenTouchOutside:NO];
        maker.style.offset = CGPointMake(0, NaviBar_H);
        maker.style.backgroundColor = nil;
        maker.style.animationDuration = 0.2;
        maker.responseTouchOutside = NO;
        GCMessage *msg = self.chatVm.globalNotices.firstObject;
        maker.alerterId = msg.msgId;
        maker.superView = self.viewController.view;
        [MWAlerter alertMaker:maker];
        WeakSelf(self);
        // 执行动画
        [awardView startTextScrollAnimationDelay:maker.style.animationDuration hideAlerterId:maker.alerterId completion:^{
            dispatch_async(dispatch_get_main_queue(), ^{
                GCLog(@"%@",weakself.chatVm.globalNotices);
                [weakself.chatVm.globalNotices removeObject:weakself.chatVm.globalNotices.firstObject];
                GCLog(@"%@",weakself.chatVm.globalNotices);
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    weakself.isShowing = NO;
                    [weakself showAwardView];// 展示活动奖励飘屏
                });
                
            });
        }];
    }
}


@end
