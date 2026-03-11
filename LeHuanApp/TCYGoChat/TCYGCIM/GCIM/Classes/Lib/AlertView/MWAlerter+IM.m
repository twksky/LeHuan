//
//  MWAlerter+IM.m
//  AFBrowser
//
//  Created by pst on 2022/3/27.
//

#import "MWAlerter+IM.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCGuardHelper_MY7.h"
#import "QX9_GCHotChatEnergyRegularView_MY7.h"
#import "QX9_GCHotChatEnergyRecordView_MY7.h"
#import "QX9_GCFamilyJoinRedPackAlertView_MY7.h"

@implementation MWAlerter (IM)

/// 守护弹窗
/// @param chatUser 和登录用户聊天的用户信息
/// @param guardianModel 守护天使信息
/// @param conditionModel 成为守护天使的条件(当前登录用户不是守护者需传)
/// @param bunttonAction 按钮事件回调
+ (instancetype)alertIMGuardWithChatUser:(GCUserModel *)chatUser guardianModel:(GCGuardianModel *)guardianModel conditionModel:(GCGuardianBecomeConditionModel *)conditionModel bunttonAction:(void(^)(NSInteger index))bunttonAction{
    
    // 背景
    CGFloat bgVW = Screen_W - 2*48;
    UIImageView * bgV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 272)];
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
    UIImageView * userHeaderImg = [UIImageView new];
    userHeaderImg.contentMode = UIViewContentModeScaleAspectFill;
    GCViewRadius(userHeaderImg, 66/2);
    [bgV addSubview:userHeaderImg];
    [userHeaderImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(bgV.mas_centerX);
        make.top.offset(38);
        make.width.mas_equalTo(66);
        make.height.mas_equalTo(66);
    }];
    // 用户头像背景图
    UIImageView * userHeaderImgBgView = [UIImageView new];
    userHeaderImgBgView.contentMode = UIViewContentModeScaleAspectFill;
    [bgV addSubview:userHeaderImgBgView];
    [userHeaderImgBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.centerY.equalTo(userHeaderImg);
//        make.top.offset(16);
        make.width.mas_equalTo(109);
        make.height.mas_equalTo(109);
    }];
    // 点击头像按钮
    UIButton *headerBtn = [UIButton new];
    userHeaderImgBgView.userInteractionEnabled = YES;
    headerBtn.userInteractionEnabled = YES;
    [userHeaderImgBgView addSubview:headerBtn];
    [headerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(userHeaderImgBgView);
    }];
    
    
    // 守护等级名称
    UILabel * levelnameLab = [UILabel new];
    levelnameLab.textColor = UIColor.whiteColor;
    levelnameLab.font = GCFont_Regular(7);
    levelnameLab.textAlignment = NSTextAlignmentCenter;
    [userHeaderImgBgView addSubview:levelnameLab];
    [levelnameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.mas_equalTo(userHeaderImgBgView.centerX);
        make.height.mas_equalTo(8);
        make.bottom.mas_equalTo(-11);
        make.width.mas_lessThanOrEqualTo(68);
    }];
    // 标题
    UILabel * titLab = [UILabel new];
    titLab.textColor = GCColor_Text1;
    titLab.font = GCFont_Semibold(18);
    titLab.textAlignment = NSTextAlignmentCenter;
    [bgV addSubview:titLab];
    [titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(userHeaderImgBgView.mas_bottom).mas_offset(18);
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.height.mas_equalTo(22);
    }];
    // 副标题
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text3;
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
    
    // 按钮
    UIButton * okBtn = [UIButton new];
    GCViewRadius(okBtn, 10);
    [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    okBtn.titleLabel.font = GCFont_Regular(16);
    okBtn.backgroundColor = GCColor_Main;
    [bgV addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.right.mas_equalTo(-20);
        make.height.mas_equalTo(44);
        make.bottom.mas_equalTo(-22);
        make.top.equalTo(desLab.mas_bottom).mas_offset(22);
    }];
    
    MWAlerter * alert = [MWAlerter alertCustomView:bgV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    
    WeakSelf(alert);
    [okBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        !bunttonAction?:bunttonAction(0);
        [alert hide];
    }];

    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        StrongSelf(alert);
        [alert hide];
    }];
    
    /*
     * 数据
     */
    UIImage *headerBgImg = [UIImage new];
    NSString *titString = @"";
    NSString *descString = @"";
    NSString *btnTitle = @"";
    // 已经成为守护天使(提升亲密度)
    if (guardianModel.user.userId == MWCache.user.userId && MWCache.user.userId > 0) {
        headerBgImg = [QX9_GCGuardHelper_MY7 getGuardianImageWithGuardianModel:guardianModel isSmall:NO];
        titString = [NSString stringWithFormat:@"已守护：%d天",guardianModel.days];
        descString = @"送礼物可提升亲密度和守护时长";
        btnTitle = @"提升亲密度";
    }
    else{
        headerBgImg = [QX9_GCGuardHelper_MY7 getGuardianImageWithGuardianModel:nil isSmall:NO];// 缺守护
        titString = @"暂无守护";
        descString = [NSString stringWithFormat:@"现在守护%@可获得“%@”关系",chatUser.gender == GCGenderTypeMale ? @"他" : @"她",conditionModel.lv.name];
        btnTitle = [NSString stringWithFormat:@"守护%@（%lld金币）",chatUser.gender == GCGenderTypeMale ? @"他" : @"她",conditionModel.coin/100];
    }
    // 主标题
    titLab.text = titString;
    // 副标题
    desLab.text = descString;
    // 按钮标题
    [okBtn setTitle:btnTitle forState:0];
    // 头像背景图
    userHeaderImgBgView.image = headerBgImg;
    
    // 守护天使头像
    if (guardianModel.user.userId == MWCache.user.userId && MWCache.user.userId > 0) {
        [userHeaderImg sd_setImageWithURL:[NSURL URLWithString:[guardianModel.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
        
        // 守护等级
        if (guardianModel.level.level >= 1) {
            levelnameLab.text = [NSString stringWithFormat:@"Lv%d %@",guardianModel.level.level,guardianModel.level.name];
        }
        else{
            levelnameLab.text = @"";
        }
    }
    else{
        [headerBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            MWToast.showMsg([NSString stringWithFormat:@"暂无守护天使，快来守护%@吧~",chatUser.gender == GCGenderTypeMale ? @"他" : @"她"]);
        }];
    }
    
    
    return alert;
}

#pragma mark - 能量合成相关
/// 甜蜜热聊 - 能量记录弹窗
+ (instancetype)alertIMEnergyRecordView{
    CGFloat width = Screen_W - 30 * 2;
    QX9_GCHotChatEnergyRecordView_MY7 *recordView = [[QX9_GCHotChatEnergyRecordView_MY7 alloc] initWithFrame:CGRectMake(0, 0, width, width * (368/315.0) + 9 + 36)];
    MWAlerterMaker *alertMaker = [MWAlerterMaker alertCustomView:recordView alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    alertMaker.level = GCAlerterLevel_RedAward;
    MWAlerter * alert = [MWAlerter alertMaker:alertMaker];
    WeakSelf(alert);
    // 关闭
    [recordView setCloseActionHandler:^{
        StrongSelf(alert);
        [alert hide];
    }];
    return alert;
}

/// 甜蜜热聊 - 规则弹窗
/// @param imageUrl 规则长图地址
+ (instancetype)alertIMEnergyRegularViewWithImageUrl:(NSString *)imageUrl{
    CGFloat width = Screen_W - 30 * 2;
    QX9_GCHotChatEnergyRegularView_MY7 *regularView = [[QX9_GCHotChatEnergyRegularView_MY7 alloc] initWithFrame:CGRectMake(0, 0, width, width * (368/315.0) + 9 + 36)];
    regularView.imageUrl = imageUrl;
    MWAlerterMaker *alertMaker = [MWAlerterMaker alertCustomView:regularView alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:YES];
    alertMaker.level = GCAlerterLevel_RedAward;
    MWAlerter * alert = [MWAlerter alertMaker:alertMaker];
    WeakSelf(alert);
    // 关闭
    [regularView setCloseActionHandler:^{
        StrongSelf(alert);
        [alert hide];
    }];
    return alert;
}

/// 加入家族红包弹窗
+ (instancetype)alertFamilyJoinRedPackViewWithViewModel:(GCFamilyJoinRedPackAlertViewModel *)viewModel {
    QX9_GCFamilyJoinRedPackAlertView_MY7 *alertView = [[QX9_GCFamilyJoinRedPackAlertView_MY7 alloc] initWithFrame:CGRectZero];
    alertView.viewModel = viewModel;
    return [MWAlerter alertCustomView:alertView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
}

@end
