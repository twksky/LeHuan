//
//  MWAlerter+Mine.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/16.
//

#import "MWAlerter+Mine.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/QX9_GCGuardHelper_MY7.h>
#import "TCYGCFillInInviteCodeView.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import "QX9_GCEditWeiChatAlertView_MY7.h"
#import "QX9_GCWeiChatLoveAlertView_MY7.h"
#import "QX9_GCWeiChatCopyAlertView_MY7.h"


@implementation MWAlerter (Mine)




/// 签到弹窗
/// @param title 标题
+ (instancetype)alertSignInWithTitle:(NSString *)title dataModel:(QX9_GCSignInTaskListModel_MY7 *)dataModel signInAction:(void(^)(GCSignInTaskItem * item, UIButton * signInBtn, void(^signInResultBlk)(BOOL isSuccess, GCSignInTaskItem * item)))signInAction closeAction:(void(^)(NSInteger index))closeAction {
    
    
    //签到成功的回调
    void(^signInResultBlkPrivate)(BOOL isSuccess, GCSignInTaskItem * item);
    
    
    CGFloat bgVW = Screen_W - 2*13;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.backgroundColor = [UIColor clearColor];
    
    
    UIImageView * headerTopV = [UIImageView new];
    headerTopV.image = [GCMineModuleService imageNamed:@"signInAlertTop"];
    [bgV addSubview:headerTopV];
    [headerTopV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(30);
        make.left.right.offset(0);
    }];
    //彩带
    UIImageView * headerTopExtraV = [UIImageView new];
    headerTopExtraV.image = [GCMineModuleService imageNamed:@"signInAlertTopExtra"];
    [bgV addSubview:headerTopExtraV];
    [headerTopExtraV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.top.offset(0);
    }];
    [bgV bringSubviewToFront:headerTopExtraV];
    
    //连续签到大字
    UILabel * desTopLab = [UILabel new];
    desTopLab.textColor = GCColorFromString(@"FFF9F9");
    desTopLab.font = GCFont_GilroyBold(24);
    
    desTopLab.layer.shadowOpacity = 1;
    desTopLab.layer.shadowRadius = 0;
    desTopLab.layer.shadowColor = GCColor_Red.CGColor;
    desTopLab.layer.shadowOffset = CGSizeMake(0, 3.0);
    desTopLab.backgroundColor = [UIColor clearColor];
    
    [headerTopV addSubview:desTopLab];
    [desTopLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headerTopV.mas_top).offset(0);
        make.centerX.offset(0);
    }];
    NSString * continunsTimesTopStr = [NSString stringWithFormat:@"%d",dataModel.days];
    NSString * strTop = [NSString stringWithFormat:@"连续签到%@天",continunsTimesTopStr];
    NSMutableAttributedString * attStrTop = [[NSMutableAttributedString alloc] initWithString:strTop];
    [attStrTop addAttributes:@{NSFontAttributeName:GCFont_GilroyBold(40)} range:[strTop rangeOfString:continunsTimesTopStr]];
    desTopLab.attributedText = attStrTop;
    
    
    //内容视图  55
    UIImageView * btnsBgV = [UIImageView new];
    btnsBgV.userInteractionEnabled = YES;
    btnsBgV.contentMode = UIViewContentModeScaleAspectFill;
    btnsBgV.image = [GCMineModuleService imageNamed:@"signInAlertContainBg"];
    [bgV addSubview:btnsBgV];
    CGFloat btnsBgVEdgeSpace = 20;
    [btnsBgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headerTopV.mas_top).offset(55);
        make.left.offset(btnsBgVEdgeSpace);
        make.right.offset(-btnsBgVEdgeSpace);
    }];
    btnsBgV.layer.cornerRadius = 20;
    btnsBgV.clipsToBounds = YES;
    [bgV sendSubviewToBack:btnsBgV];
    
    //连续签到文字描述
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(12);
    [btnsBgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(30);
        make.centerX.offset(0);
    }];
    NSString * continunsTimesStr =  [NSString stringWithFormat:@"%d",dataModel.days];
    
    NSString * str = @"";// [NSString stringWithFormat:@"%@您已连续签到%@天啦！",(dataModel.days > 0)?@"可喜可贺！":@"",continunsTimesStr];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Red} range:[str rangeOfString:continunsTimesStr]];
    desLab.attributedText = attStr;
   
    [btnsBgV layoutIfNeeded];
    
    //签到按钮
    UIButton * signInBtn = [UIButton new];

    [signInBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [signInBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    
    [signInBtn setTitleColor:GCColorFromString(@"DBDBDD") forState:UIControlStateDisabled];
    [signInBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateDisabled];
    
    signInBtn.titleLabel.font = GCFont_Regular(16);
    
    [signInBtn setTitle:@"签到" forState:UIControlStateNormal];
    [signInBtn setTitle:@"已签到" forState:UIControlStateDisabled];
    
    signInBtn.layer.cornerRadius = 10;
    signInBtn.clipsToBounds = YES;
    
    [btnsBgV addSubview:signInBtn];
    signInBtn.enabled = !dataModel.today;
    WeakSelf(self);
    signInResultBlkPrivate = ^(BOOL success, GCSignInTaskItem * item) {
        if (success) {
            dataModel.days = dataModel.days + 1;
            dataModel.today = YES;
            //刷新显示
            NSString * continunsTimesStr =  [NSString stringWithFormat:@"%d",dataModel.days];
            NSString * str = @"";// [NSString stringWithFormat:@"%@您已连续签到%@天啦！",(dataModel.days > 0)?@"可喜可贺！":@"",continunsTimesStr];
            NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
            [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Red} range:[str rangeOfString:continunsTimesStr]];
            desLab.attributedText = attStr;
           
            [btnsBgV layoutIfNeeded];
            
            NSString * continunsTimesTopStr = [NSString stringWithFormat:@"%d",dataModel.days];
            NSString * strTop = [NSString stringWithFormat:@"连续签到%@天",continunsTimesTopStr];
            NSMutableAttributedString * attStrTop = [[NSMutableAttributedString alloc] initWithString:strTop];
            [attStrTop addAttributes:@{NSFontAttributeName:GCFont_GilroyBold(40)} range:[strTop rangeOfString:continunsTimesTopStr]];
            desTopLab.attributedText = attStrTop;
            
            NSInteger currTag = item.rewardId + 1000;
            UIButton * itemBtn =  [btnsBgV viewWithTag:currTag];
            if (itemBtn) {
                [itemBtn.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
                [weakself addSignInBtn:itemBtn data:item complete:YES isCurr:NO];
            }
        }
    };
    
    //签到天数 按钮
    NSInteger numOfLine = 4; //一行多少个
    CGFloat leftSpace = 23;
    CGFloat betweenXSpace = 8;
    CGFloat btnW = (bgVW - betweenXSpace*(numOfLine - 1) - 2*leftSpace - 2*btnsBgVEdgeSpace)/numOfLine;
    CGFloat btnH = btnW*72.0/60;
    CGFloat betweenYSpace = 8;
    
    NSArray * dataArr = dataModel.rewards;
    
    UIButton * lastBtn = nil;
    for (int i = 0 ;i < dataArr.count; i ++) {
        //行
        int rowNum = i/numOfLine;
        //列
        int lineNum = i%numOfLine;
        
        
        
        UIButton * itemBtn = [UIButton new];
        itemBtn.tag = i;
        
        itemBtn.layer.cornerRadius = 8;
        itemBtn.clipsToBounds = YES;

        [btnsBgV addSubview:itemBtn];
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            //x
            make.left.offset((btnW + betweenXSpace)*lineNum + leftSpace);
            //y
            make.top.offset((btnH + betweenYSpace)*rowNum + desLab.bottom + 15);
            
           
            make.height.mas_equalTo(btnH);
            
            if (i == 6) {
                //最后一个 两倍大
                make.width.mas_equalTo(btnW*2+betweenXSpace);
            } else {
                make.width.mas_equalTo(btnW);
            }
            
//            //bottom
//            if (i == dataArr.count - 1) {
//                make.bottom.offset(-20);
//            }
        }];
        
        //按钮视图
        GCSignInTaskItem * item = dataArr[i];
        itemBtn.tag = item.rewardId + 1000;
        [self addSignInBtn:itemBtn data:item complete:(i >= dataModel.days)?NO:YES isCurr:dataModel.today?NO:(i == dataModel.days)];
        
        //奖励项点击
        [itemBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
 
            
            if (dataModel.today) {
                //今日已签到
                if (item.day <= dataModel.days) {
                    
                    MWToast.showMsg(@"您今天已经签到过了，明天再来吧~");
                    
                } else {
                    MWToast.showMsg( [NSString stringWithFormat:@"连续签到%d天可获得%d%@奖励哦~",item.day,item.num/100,item.name?:@""]);
                }
            } else {
                //今日未签到
                if (item.day <= dataModel.days) {
                    MWToast.showMsg(@"这天已经签到过啦，今天还没哦~");
                }
                else if (item.day == (dataModel.days + 1)) {
                   
                    !signInAction?:signInAction(item,signInBtn,signInResultBlkPrivate);
                }
                else {
                    MWToast.showMsg( [NSString stringWithFormat:@"连续签到%d天可获得%d%@奖励哦~",item.day,item.num/100,item.name?:@""]);
                }
            }

        }];
        
        if (i == dataArr.count - 1) {
            lastBtn = itemBtn;
        }
        
    }
    
    
    [signInBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        if (lastBtn) {
            make.top.equalTo(lastBtn.mas_bottom).offset(20);
        } else {
            make.top.equalTo(desLab.mas_bottom).offset(20);
        }
        make.left.offset(22);
        make.right.offset(-22);
        make.height.mas_equalTo(50);
        make.bottom.offset(-22);
    }];
    
    
    WeakSelf(signInBtn);
    
    [signInBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(signInBtn);
         //签到按钮点击
        GCSignInTaskItem * item = nil;
        if (dataModel.rewards.count > dataModel.days) {
            item = dataModel.rewards[dataModel.days];
        }
        !signInAction?:signInAction(item,signInBtn,signInResultBlkPrivate);
    }];
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCMineModuleService imageNamed:@"signInAlertClose"] forState:UIControlStateNormal];
    
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(btnsBgV.mas_bottom).offset(24);
        make.width.height.mas_equalTo(32);
        make.bottom.offset(-20);
    }];
    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    

    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:bgV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    maker.level = GCAlerterLevel_SignIn;//
    maker.willHideHandle = ^(MWAlerter *alerter, MWAlerterHideReason reason) {
        MWCache.signAlerterClosed = YES;
    };
//    UIViewController * tabItemVc = [GoChat.currentVc.navigationController.viewControllers firstObject];
//    maker.superView = tabItemVc.tabBarController.view;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    WeakSelf(alert);
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];

    
    return alert;

}

/// 签到按钮的不同状态
/// @param btn 按钮
/// @param data 数据
/// @param complete 是否完成
/// @param isCurr 当前天的项
+ (void)addSignInBtn:(UIButton *)btn data:(GCSignInTaskItem *)data complete:(BOOL)complete isCurr:(BOOL)isCurr {

    //天数
    UILabel * dayLab = [UILabel new];
    [btn addSubview:dayLab];
    [dayLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.offset(3);
    }];
    dayLab.text =  [NSString stringWithFormat:@"第%d天",data.day];

    UIImageView * iconV = [UIImageView new];
    [btn addSubview:iconV];
    [iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.offset(5);
        make.width.height.mas_equalTo(34);
    }];
    [iconV sd_setImageWithURL:[NSURL URLWithString:data.pic] placeholderImage:PlaceholderImage_Default];
    
    //数量
    QX9_GCStrokeLabel_MY7 * numLab = [QX9_GCStrokeLabel_MY7 new];
    numLab.textColor = GCColor_Red;
    numLab.font = GCFont_Bold(12);
    numLab.strokeWidth = 1.5;
    numLab.strokeColor = [UIColor colorWithHexString:@"FFFFFF"];
    [btn addSubview:numLab];
    [numLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(iconV.mas_bottom).offset(2);
        make.left.equalTo(iconV.mas_centerX).offset(0);
    }];

    numLab.text =  [NSString stringWithFormat:@"x%d",data.num/100];
    
    //已领取的遮罩层
    UIView * burV  = [UIView new];
    burV.backgroundColor = [UIColor colorWithWhite:1 alpha:0.6];
    burV.userInteractionEnabled = NO;
    [btn addSubview:burV];
    [burV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(btn);
    }];
    UIImageView * selectIconV = [UIImageView new];
    selectIconV.image = [GCMineModuleService imageNamed:@"selectRadio"];
    [burV addSubview:selectIconV];
    [selectIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.right.offset(0);
        make.width.height.mas_equalTo(18);
    }];
    
    if (data.day == 7) {
        //金色
        [btn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"FEF5D4")] forState:UIControlStateNormal];\
        dayLab.textColor = GCColor_Text1;
        dayLab.font = GCFont_Semibold(12);
    } else {
        //灰色
        [btn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"EEEEEF")] forState:UIControlStateNormal];
        dayLab.textColor = GCColor_Text4;
        dayLab.font = GCFont_Regular(12);
    }
    
    if (data.day == 7) {
        
        if (complete) {
            btn.layer.borderColor = GCColor_Red_Disable.CGColor;
            btn.layer.borderWidth = 2;
            //红色
            dayLab.textColor = GCColor_Red;
            dayLab.font = GCFont_Semibold(12);
            [btn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"FFE0E8")] forState:UIControlStateNormal];
            burV.hidden = NO;
        } else {
            
            burV.hidden = YES;
            btn.layer.borderWidth = 0;
            
            //灰色
            dayLab.textColor = GCColor_Text1;
            dayLab.font = GCFont_Semibold(12);
        }
        
        if (isCurr) {
            btn.layer.borderColor = GCColor_Red_Disable.CGColor;
            btn.layer.borderWidth = 2;
            
            //红色
            dayLab.textColor = GCColor_Red;
            dayLab.font = GCFont_Semibold(12);
            
            [btn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"FFE0E8")] forState:UIControlStateNormal];
        }
        
        
    } else {
        
        if (complete) {
            btn.layer.borderColor = GCColor_Red_Disable.CGColor;
            btn.layer.borderWidth = 2;
            //红色
            dayLab.textColor = GCColor_Red;
            dayLab.font = GCFont_Regular(12);
            [btn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"FFE0E8")] forState:UIControlStateNormal];
            burV.hidden = NO;
        } else {
            
            burV.hidden = YES;
            btn.layer.borderWidth = 0;
            
            //灰色
            dayLab.textColor = GCColor_Text4;
            dayLab.font = GCFont_Regular(12);
        }
        
        if (isCurr) {
            
            burV.hidden = YES;
            
            btn.layer.borderColor = GCColor_Red_Disable.CGColor;
            btn.layer.borderWidth = 2;
            
            //红色
            dayLab.textColor = GCColor_Red;
            dayLab.font = GCFont_Regular(12);
            
            [btn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"FFE0E8")] forState:UIControlStateNormal];
        }
        
    }
   

}

/// 签到后的分享弹窗
/// @param rewardStr 奖励内容
/// @param shareAction 分享点击
+ (instancetype)alertSignInShareWithRewardStr:(NSString *)rewardStr
                                    rewardPic:(NSString *)rewardPic
                                  rewardTitle:(NSString *)rewardTitle
                                  shareAction:(void(^)(void))shareAction {
    CGFloat bgVW = Screen_W - 2*32;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.backgroundColor = [UIColor clearColor];
    
    
//    UIImageView * headerTopV = [UIImageView new];
//    headerTopV.image = [GCMineModuleService imageNamed:@"SignInAlertShareTop"];
//    [bgV addSubview:headerTopV];
//    [headerTopV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.top.offset(0);
//        make.centerX.offset(0);
//    }];

    //内容视图  55
    UIImageView * btnsBgV = [UIImageView new];
    btnsBgV.userInteractionEnabled = YES;
    btnsBgV.contentMode = UIViewContentModeScaleAspectFill;
    btnsBgV.image = [GCMineModuleService imageNamed:@"signInAlertContainBg"];
    [bgV addSubview:btnsBgV];
    [btnsBgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(0);
        make.right.offset(0);
    }];
    btnsBgV.layer.cornerRadius = 20;
    btnsBgV.clipsToBounds = YES;
    [bgV sendSubviewToBack:btnsBgV];
    
    //礼物图标
    UIImageView * giftIconV = [UIImageView new];
    giftIconV.contentMode = UIViewContentModeScaleAspectFit;
    [giftIconV sd_setImageWithURL:[NSURL URLWithString:rewardPic] placeholderImage:PlaceholderImage_Default];
    [btnsBgV addSubview:giftIconV];
    [giftIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(btnsBgV).offset(16);
        make.centerX.offset(0);
        make.height.mas_equalTo(109);
        make.width.mas_equalTo(144);
    }];
    
    //奖励文字
    UILabel * headerTopExtraV = [UILabel new];
    headerTopExtraV.textAlignment = NSTextAlignmentCenter;
    headerTopExtraV.font = GCFont_GilroyExtraBoldItalic(24);
    UIColor * extraColor = [UIColor colorWithPatternImage:[UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"F53A67"), GCColorFromString(@"#FF7440")] type:MWUIImageGradientTypeVertical locations:@[@0.5,@1] size:CGSizeMake(30, 30) cornerRadiusArray:nil]];
    headerTopExtraV.textColor = extraColor;
    headerTopExtraV.text = rewardTitle;
    [btnsBgV addSubview:headerTopExtraV];
    [headerTopExtraV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(giftIconV.mas_bottom).offset(17);
        make.left.offset(22);
        make.right.offset(-22);
    }];
    [btnsBgV bringSubviewToFront:headerTopExtraV];
    [headerTopExtraV layoutIfNeeded];
  
    
    //文字描述
    UILabel * desLab = [UILabel new];
    desLab.numberOfLines = 0;
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(12);
    desLab.textAlignment = NSTextAlignmentCenter;
    
    [btnsBgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(headerTopExtraV.mas_bottom).offset(8);
        make.left.offset(16);
        make.right.offset(-16);
    }];
    NSString * str = [NSString stringWithFormat:@"成功邀请好友后，%@将翻倍！ \n（今天24点前有效）",rewardStr];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Red} range:[str rangeOfString:rewardStr]];
    desLab.attributedText = attStr;
    
    
    //签到按钮
    UIButton * shareBtn = [UIButton new];
    [shareBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [shareBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];

    [shareBtn setTitleColor:GCColorFromString(@"DBDBDD") forState:UIControlStateDisabled];
    [shareBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateDisabled];

    shareBtn.titleLabel.font = GCFont_Regular(16);
    
    [shareBtn setTitle:@"邀请好友，奖励翻倍" forState:UIControlStateNormal];

    shareBtn.layer.cornerRadius = 10;
    shareBtn.clipsToBounds = YES;

    [btnsBgV addSubview:shareBtn];
    [shareBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(desLab.mas_bottom).offset(22);
        make.left.offset(22);
        make.right.offset(-22);
        make.height.mas_equalTo(50);
        make.bottom.offset(-22);
    }];

    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCMineModuleService imageNamed:@"signInAlertClose"] forState:UIControlStateNormal];

    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(btnsBgV.mas_bottom).offset(24);
        make.width.height.mas_equalTo(32);
        make.bottom.offset(-20);
    }];
    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    
    MWAlerterMaker *alertMaker = [MWAlerterMaker alertCustomView:bgV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    alertMaker.level = GCAlerterLevel_SignInReward;
    MWAlerter * alert = [MWAlerter alertMaker:alertMaker];
    
    
  
    WeakSelf(alert);
    
    [shareBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
         //签到按钮点击
        StrongSelf(alert);
        [alert hide];
        !shareAction?:shareAction();
    }];
    
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];

    
    return alert;
}
// 我的弹窗 发现版本 app评价 上传真人照片
+ (instancetype)alertMineWithType:(GCMineAlertType)type
                            title:(NSString *)title
                              des:(NSString *)des
                        actionBlk:(void(^)(NSInteger index))actionBlk {
    
    // 背景
    CGFloat bgVW = 250;
    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.backgroundColor = [UIColor clearColor];
    
    
    //头部
    UIImageView * topImgV = [UIImageView new];
    topImgV.image = [GCMineModuleService imageNamed:@"alertStarTop"];
    [bgV addSubview:topImgV];
    [topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(0);
        make.top.offset(0);
    }];

    // 渐变背景
    UIImageView * headerBgV = [UIImageView new];
    headerBgV.image = [GCMineModuleService imageNamed:@"alertBgNew"];
    headerBgV.contentMode = UIViewContentModeScaleToFill;
    [bgV addSubview:headerBgV];
    [headerBgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topImgV.mas_centerY);
        make.left.right.bottom.offset(0);
    }];
    headerBgV.layer.cornerRadius = 20;
    headerBgV.clipsToBounds = YES;
    [bgV sendSubviewToBack:headerBgV];
    
  
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCMineModuleService imageNamed:@"alertClose"] forState:UIControlStateNormal];
    
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-20);
        make.top.equalTo(headerBgV).offset(28);
        make.width.height.mas_equalTo(26);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(24 );
    titleLab.textAlignment = NSTextAlignmentLeft;
    titleLab.text = title;
    [bgV addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.centerY.equalTo(closeBtn);
    }];
    [titleLab setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    
    UILabel * desLab = [UILabel new];
    desLab.numberOfLines = 0;
    desLab.textColor = GCColor_Text4;
    desLab.font = GCFont_Regular(14);
    desLab.textAlignment = NSTextAlignmentLeft;
    desLab.text = des;
    [bgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLab.mas_bottom).offset(12);
        make.left.offset(26);
        make.right.offset(-26);
    }];
    [desLab setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    
    NSArray * itemArr = nil;
    switch (type) {
        case  GCMineAlertTypeUpdate : //升级
        {
            itemArr = @[@"立即升级"];
            topImgV.image = [GCMineModuleService imageNamed:@"alertStarTop"];
            
        }
            break;
        case GCMineAlertTypeComment : //评论
        {
            itemArr = @[@"去好评"];
            topImgV.image = [GCMineModuleService imageNamed:@"alertCommentTop"];
        }
            break;
        case GCMineAlertTypeRealAuth : //真人认证:
        {
            itemArr = @[@"我知道了"];
            topImgV.image = [GCMineModuleService imageNamed:@"alertCardTop"];
            closeBtn.hidden = YES;
        }
            break;
            
        case  GCMineAlertTypeForceUpdate : //强制升级
        {
            itemArr = @[@"立即升级"];
            topImgV.image = [GCMineModuleService imageNamed:@"alertStarTop"];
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
                make.top.equalTo(desLab.mas_bottom).offset(33);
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
    
    MWAlerter * alert;
    if (type == GCMineAlertTypeForceUpdate || type == GCMineAlertTypeUpdate) {
        alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
    }
    else{
        alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    }
     
    
    WeakSelf(alert);
    for (UIButton * actionBtn in actionBtnArr) {
        [actionBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(alert);
            !actionBlk?:actionBlk(actionBtn.tag);
            [alert hide];
        }];
    }

    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];

    
    return alert;
    
}
#pragma mark - 守护弹窗
/// 守护弹窗
/// @param title 标题
/// @param des 副标题
/// @param desColor 副标题颜色
/// @param headerUrl 大头像
/// @param headerSmallUrl 小头像
/// @param itemArr 按钮列表
/// @param isFirstBtnRed 第一个按钮是否为红底
/// @param guardianModel 守护天使信息（小头像为守护天使）
/// @param isRedName 是否需要显示贵族红名 如果title 是昵称的话，外部传参需要判读贵族红名
/// @param isAnonymous 是否匿名守护（匿名守护 && 目标用户不是登录用户 && 守护者也不是登录用户）
+ (instancetype)alertGuardWithTitle:(NSString *)title des:(NSString *)des desColor:(UIColor *)desColor headerUrl:(NSString *)headerUrl headerSmallUrl:(NSString *)headerSmallUrl itemArr:(NSArray <NSString *> *)itemArr closeAction:(void(^)(NSInteger index))closeAction isFirstBtnRed:(BOOL)isFirstBtnRed guardianModel:(GCGuardianModel *)guardianModel isRedName:(BOOL)isRedName isAnonymous:(BOOL)isAnonymous
{
    
    // 背景
    CGFloat bgVW = Screen_W - 2*48;
    UIImageView * bgV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
    bgV.image = [GCModuleService imageNamed:@"guard_toast_bg"];
    GCViewRadius(bgV, 16);
    bgV.userInteractionEnabled = YES;
    //关闭按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"guard_toast_close"] forState:UIControlStateNormal];
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(22);
    }];
    // 用户头像大
    UIImageView * userHeaderImgV = [UIImageView new];
    userHeaderImgV.contentMode = UIViewContentModeScaleAspectFill;
    [bgV addSubview:userHeaderImgV];
    [userHeaderImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(bgV.mas_centerX).mas_offset(-14);
        make.top.offset(33);
        make.width.height.mas_equalTo(80);
    }];
    GCViewRadius(userHeaderImgV, 40);
    [userHeaderImgV sd_setImageWithURL:[NSURL URLWithString:[headerUrl gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
    /*
     * 用户头像小
     */
    // 小头像
    UIImageView * userHeaderImgSmall = [UIImageView new];
    userHeaderImgSmall.contentMode = UIViewContentModeScaleAspectFill;
    [bgV addSubview:userHeaderImgSmall];
    [userHeaderImgSmall mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(userHeaderImgV.mas_left).mas_offset(50 + 12);
        make.top.mas_equalTo(58 + 12);
        make.width.height.mas_equalTo(38);
    }];
    GCViewRadius(userHeaderImgSmall, 19);
    // 小头像等级背景
    UIImageView *userHeaderImgSmallBg = [UIImageView new];
    [bgV addSubview:userHeaderImgSmallBg];
    [userHeaderImgSmallBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.centerX.equalTo(userHeaderImgSmall);
        make.width.height.mas_equalTo(60);
    }];
    
    // 守护等级名称
    UILabel * levelnameLab = [UILabel new];
    levelnameLab.textColor = UIColor.whiteColor;
    levelnameLab.font = GCFont_Semibold(6.6);
    levelnameLab.textAlignment = NSTextAlignmentCenter;
    [userHeaderImgSmallBg addSubview:levelnameLab];
    [levelnameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(userHeaderImgSmallBg.centerX);
        make.height.mas_equalTo(7);
        make.bottom.mas_equalTo(-8);
        make.width.mas_lessThanOrEqualTo(37);
    }];
    
    // 守护天使背景图片
    userHeaderImgSmallBg.image = [QX9_GCGuardHelper_MY7 getGuardianImageWithGuardianModel:guardianModel isSmall:YES];
    // 守护等级
    if (guardianModel) {
        if (guardianModel.level.level > 0) {
            levelnameLab.text = guardianModel.level.name;
        }
        else{
            levelnameLab.text = @"守护天使";
        }
    }
    // 守护天使头像
    if (isAnonymous) {
        userHeaderImgSmall.image = [GCModuleService imageNamed:@"guard_anonymous"];
    }
    else{
        [userHeaderImgSmall sd_setImageWithURL:[NSURL URLWithString:[headerSmallUrl gc_imageUrlWithQuality:10]] placeholderImage:nil];
    }
    
    
    // 主标题
    UILabel * titLab = [UILabel new];
    titLab.textColor = isRedName ? GCColor_Main : GCColor_Text1;
    titLab.font = GCFont_Semibold(18);
    titLab.textAlignment = NSTextAlignmentCenter;
    titLab.text = title;
    [bgV addSubview:titLab];
    [titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(userHeaderImgV.mas_bottom).mas_offset(30);
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.height.mas_equalTo(22);
    }];
    // 副标题
    UILabel * desLab = [UILabel new];
    desLab.textColor = desColor;
    desLab.font = GCFont_Regular(12);
    desLab.textAlignment = NSTextAlignmentCenter;
    desLab.numberOfLines = 0;
    desLab.text = des;
    [bgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titLab.mas_bottom).mas_offset(5);
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.height.mas_greaterThanOrEqualTo(16);
    }];
    
    // 底部按钮区
    NSMutableArray * actionBtnArr = [NSMutableArray array];
    for (int i = 0; i < itemArr.count; i ++) {
        NSString * btnStr = itemArr[i];
        UIButton * okBtn = [UIButton new];
        GCViewRadius(okBtn, 10);
        [okBtn setTitle:btnStr forState:UIControlStateNormal];
        okBtn.tag = i;
        if (i == 0 && isFirstBtnRed == YES) {
            //第一个 红底 白字
            [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            okBtn.titleLabel.font = GCFont_Regular(16);
            okBtn.backgroundColor = GCColor_Main;
        } else {
            [okBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
            okBtn.titleLabel.font = GCFont_Regular(12);
            okBtn.backgroundColor = GCColorFromString(@"F7F7F8");
        }
        
        [bgV addSubview:okBtn];
        [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            switch (itemArr.count) {
                    // 1个按钮
                case 1:
                {
                    make.top.equalTo(desLab.mas_bottom).offset(22);
                    make.left.offset(20);
                    make.right.offset(-20);
                    make.height.mas_equalTo(44);
                    make.bottom.offset(-20);
                }
                    break;
                    // 两个按钮
                case 2:
                {
                    if (i == 0) {
                        make.top.equalTo(desLab.mas_bottom).offset(22);
                        make.left.offset(20);
                        make.right.offset(-20);
                        make.height.mas_equalTo(44);
                    }
                    else{
                        make.top.equalTo(desLab.mas_bottom).offset(76);
                        make.left.offset(20);
                        make.right.offset(-20);
                        make.bottom.offset(-20);
                        make.height.mas_equalTo(44);
                    }
                }
                    break;
                    // 三个按钮
                case 3:
                {
                    if (i == 0) {
                        make.top.equalTo(desLab.mas_bottom).offset(22);
                        make.left.offset(20);
                        make.right.offset(-20);
                        make.height.mas_equalTo(44);
                    }
                    else{
                        CGFloat btnWidth = (Screen_W - 48 * 2 - 20 * 2 - 6)/2.0;
                        make.top.equalTo(desLab.mas_bottom).offset(76);
                        make.width.mas_equalTo(btnWidth);
                        make.bottom.offset(-20);
                        make.height.mas_equalTo(44);
                        if (i == 1) {
                            make.left.mas_equalTo(20);
                        }
                        if (i == 2) {
                            make.right.mas_equalTo(-20);
                        }
                    }
                }
                    break;
                    // 四个按钮
                case 4:
                {
                    if (i == 0) {
                        make.top.equalTo(desLab.mas_bottom).offset(22);
                        make.left.offset(20);
                        make.right.offset(-20);
                        make.height.mas_equalTo(44);
                    }
                    else{
                        CGFloat btnWidth = (Screen_W - 48 * 2 - 20 * 2 - 6 * 2)/3.0;
                        make.top.equalTo(desLab.mas_bottom).offset(76);
                        make.width.mas_equalTo(btnWidth);
                        make.bottom.offset(-20);
                        make.height.mas_equalTo(44);
                        if (i == 1) {
                            make.left.mas_equalTo(20);
                        }
                        if (i == 2) {
                            make.left.mas_equalTo(20 + btnWidth + 6);
                        }
                        if (i == 3) {
                            make.right.mas_equalTo(-20);
                        }
                    }
                }
                    break;
                default:
                    break;
            }
        }];
        [actionBtnArr addObject:okBtn];
    }

    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    
  
    MWAlerter * alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];

    WeakSelf(alert);
    for (UIButton * actionBtn in actionBtnArr) {
        [actionBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(alert);
            !closeAction?:closeAction(actionBtn.tag);
            [alert hide];
        }];
    }

    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];

    
    return alert;
}
/// 守护弹窗（守护列表：我守护的，守护我的 使用）
/// @param title 标题
/// @param des 副标题
/// @param desColor 副标题颜色
/// @param headerUrl 大头像
/// @param itemArr 按钮列表
/// @param isFirstBtnRed 第一个按钮是否为红底
/// @param guardianModel 守护天使信息（小头像为守护天使）
/// @param isRedName 是否需要显示贵族红名 如果title 是昵称的话，外部传参需要判读贵族红名
/// @param isShowWing 是否显示守护翅膀
+ (instancetype)alertGuardListWithTitle:(NSString *)title des:(NSString *)des desColor:(UIColor *)desColor headerUrl:(NSString *)headerUrl itemArr:(NSArray <NSString *> *)itemArr closeAction:(void(^)(NSInteger index))closeAction isFirstBtnRed:(BOOL)isFirstBtnRed guardianModel:(GCGuardianModel *)guardianModel isRedName:(BOOL)isRedName isShowWing:(BOOL)isShowWing;{
    /*
     * UI
     */
    // 背景
    CGFloat bgVW = Screen_W - 2*48;
    UIImageView * bgV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 100)];
//    bgV.image = [GCModuleService imageNamed:@"guard_toast_bg"];
    bgV.image = [GCModuleService imageNamed:@"guard_toast_bg"];
    GCViewRadius(bgV, 16);
    bgV.userInteractionEnabled = YES;
    //关闭按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"guard_toast_close"] forState:UIControlStateNormal];
    [bgV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(22);
    }];
    // 用户头像
    UIImageView * userHeaderImgV = [UIImageView new];
    userHeaderImgV.contentMode = UIViewContentModeScaleAspectFill;
    [bgV addSubview:userHeaderImgV];
    [userHeaderImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(bgV.mas_centerX);
        make.top.offset(33);
        make.width.height.mas_equalTo(80);
    }];
    GCViewRadius(userHeaderImgV, 40);
    // 守护天使头像背景
    UIImageView *userHeaderImgBg = [UIImageView new];
    [bgV addSubview:userHeaderImgBg];
    [userHeaderImgBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.centerX.equalTo(userHeaderImgV);
        make.width.height.mas_equalTo(109);
    }];
    
    // 守护等级名称
    UILabel * levelnameLab = [UILabel new];
    levelnameLab.textColor = UIColor.whiteColor;
    levelnameLab.font = GCFont_Semibold(6.6);
    levelnameLab.textAlignment = NSTextAlignmentCenter;
    [userHeaderImgBg addSubview:levelnameLab];
    [levelnameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(userHeaderImgBg.centerX);
        make.height.mas_equalTo(8);
        make.bottom.mas_equalTo(-11);
        make.width.mas_lessThanOrEqualTo(68);
    }];
    
    // 主标题
    UILabel * titLab = [UILabel new];
    titLab.font = GCFont_Semibold(18);
    titLab.textAlignment = NSTextAlignmentCenter;
    [bgV addSubview:titLab];
    [titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(userHeaderImgV.mas_bottom).mas_offset(32);
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.height.mas_equalTo(22);
    }];
    // 副标题
    UILabel * desLab = [UILabel new];
    desLab.font = GCFont_Regular(12);
    desLab.textAlignment = NSTextAlignmentCenter;
    desLab.numberOfLines = 0;
    [bgV addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titLab.mas_bottom).mas_offset(5);
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.height.mas_greaterThanOrEqualTo(16);
    }];
    
    // 底部按钮区
    NSMutableArray * actionBtnArr = [NSMutableArray array];
    for (int i = 0; i < itemArr.count; i ++) {
        NSString * btnStr = itemArr[i];
        UIButton * okBtn = [UIButton new];
        GCViewRadius(okBtn, 10);
        [okBtn setTitle:btnStr forState:UIControlStateNormal];
        okBtn.tag = i;
        if (i == 0 && isFirstBtnRed == YES) {
            //第一个 红底 白字
            [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
            okBtn.titleLabel.font = GCFont_Regular(16);
            okBtn.backgroundColor = GCColor_Main;
        } else {
            [okBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
            okBtn.titleLabel.font = GCFont_Regular(12);
            okBtn.backgroundColor = GCColorFromString(@"F7F7F8");
        }
        
        [bgV addSubview:okBtn];
        [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            switch (itemArr.count) {
                    // 1个按钮
                case 1:
                {
                    make.top.equalTo(desLab.mas_bottom).offset(22);
                    make.left.offset(20);
                    make.right.offset(-20);
                    make.height.mas_equalTo(44);
                    make.bottom.offset(-20);
                }
                    break;
                    // 两个按钮
                case 2:
                {
                    if (isFirstBtnRed) {
                        if (i == 0) {
                            make.top.equalTo(desLab.mas_bottom).offset(22);
                            make.left.offset(20);
                            make.right.offset(-20);
                            make.height.mas_equalTo(44);
                        }
                        else{
                            make.top.equalTo(desLab.mas_bottom).offset(76);
                            make.left.offset(20);
                            make.right.offset(-20);
                            make.bottom.offset(-20);
                            make.height.mas_equalTo(44);
                        }
                    }
                    else{
                        CGFloat btnWidth = (Screen_W - 48 * 2 - 20 * 2 - 6)/2.0;
                        if (i == 0) {
                            make.top.equalTo(desLab.mas_bottom).offset(22);
                            make.left.offset(20);
                            make.width.mas_equalTo(btnWidth);
                            make.height.mas_equalTo(44);
                            make.bottom.offset(-20);
                        }
                        else{
                            make.top.equalTo(desLab.mas_bottom).offset(22);
                            make.right.offset(-20);
                            make.width.mas_equalTo(btnWidth);
                            make.height.mas_equalTo(44);
                            make.bottom.offset(-20);
                        }
                    }
                    
                }
                    break;
                    // 三个按钮
                case 3:
                {
                    if (i == 0) {
                        make.top.equalTo(desLab.mas_bottom).offset(22);
                        make.left.offset(20);
                        make.right.offset(-20);
                        make.height.mas_equalTo(44);
                    }
                    else{
                        CGFloat btnWidth = (Screen_W - 48 * 2 - 20 * 2 - 6)/2.0;
                        make.top.equalTo(desLab.mas_bottom).offset(76);
                        make.width.mas_equalTo(btnWidth);
                        make.bottom.offset(-20);
                        make.height.mas_equalTo(44);
                        if (i == 1) {
                            make.left.mas_equalTo(20);
                        }
                        if (i == 2) {
                            make.right.mas_equalTo(-20);
                        }
                    }
                }
                    break;
                    // 四个按钮
                case 4:
                {
                    if (i == 0) {
                        make.top.equalTo(desLab.mas_bottom).offset(22);
                        make.left.offset(20);
                        make.right.offset(-20);
                        make.height.mas_equalTo(44);
                    }
                    else{
                        CGFloat btnWidth = (Screen_W - 48 * 2 - 20 * 2 - 6 * 2)/3.0;
                        make.top.equalTo(desLab.mas_bottom).offset(76);
                        make.width.mas_equalTo(btnWidth);
                        make.bottom.offset(-20);
                        make.height.mas_equalTo(44);
                        if (i == 1) {
                            make.left.mas_equalTo(20);
                        }
                        if (i == 2) {
                            make.left.mas_equalTo(20 + btnWidth + 6);
                        }
                        if (i == 3) {
                            make.right.mas_equalTo(-20);
                        }
                    }
                }
                    break;
                default:
                    break;
            }
        }];
        [actionBtnArr addObject:okBtn];
    }
    /*
     * 数据
     */
    // 头像
    [userHeaderImgV sd_setImageWithURL:[NSURL URLWithString:[headerUrl gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
    // 需要显示守护翅膀
    if (isShowWing) {
        userHeaderImgBg.image = [QX9_GCGuardHelper_MY7 getGuardianImageWithGuardianModel:guardianModel isSmall:NO];
        // 守护等级
        if (guardianModel.level.level >= 1) {
            levelnameLab.text = [NSString stringWithFormat:@"Lv%d %@",guardianModel.level.level,guardianModel.level.name];
        }
        GCViewRadius(userHeaderImgV, 34);
        [userHeaderImgV mas_updateConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(68);
        }];
    }
    // 主标题
    titLab.text = title;
    titLab.textColor = isRedName ? GCColor_Main : GCColor_Text1;
    // 副标题
    desLab.text = des;
    desLab.textColor = desColor;

    [bgV layoutIfNeeded];
    CGFloat height = [bgV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = bgVW;
    CGRect frame = bgV.frame;
    frame.size.height = height;
    frame.size.width = width;
    bgV.frame = frame;
    
  
    MWAlerter * alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];

    WeakSelf(alert);
    for (UIButton * actionBtn in actionBtnArr) {
        [actionBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(alert);
            !closeAction?:closeAction(actionBtn.tag);
            [alert hide];
        }];
    }

    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];
    
    
    
    
    return alert;
}

/// 填写邀请码弹窗
/// @param completion 回调
+ (instancetype)alertFillInInviteCode:(void(^)(BOOL isCancel, NSString *_Nullable inviteCode, dispatch_block_t hideHandler))completion {
    GCFillInInviteCodeView *contentView = [[GCFillInInviteCodeView alloc] initWithFrame:CGRectMake(0, 0, 240, 258)];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    maker.observeKeyboardEnable = YES;
    [maker style].cornerRadius = 16;
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    void(^hideBlock)(void) = ^ {
        [weakalerter hide];
    };
    contentView.cancelHandler = ^{
        [weakalerter hide];
        !completion ?: completion(YES, nil, nil);
    };
    contentView.doneHandler = ^(NSString * _Nonnull text) {
        !completion ?: completion(NO, text, hideBlock);
    };
    return alerter;
}



@end
