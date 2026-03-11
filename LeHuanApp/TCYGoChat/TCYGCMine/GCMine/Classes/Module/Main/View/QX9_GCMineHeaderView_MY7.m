//
//  GCMineHeaderView.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/14.
//

#import "QX9_GCMineHeaderView_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import <GCPublic/NSDate+Extension.h>

#import <MWDataSync/MWDataSync.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCBannerView_MY7.h"
#import "QX9_GCMineSignInView_MY7.h"
#import "UIView+Gradient.h"

@interface QX9_GCMineHeaderView_MY7 ()


/// 背景点击响应按钮
@property (nonatomic, strong) UIButton * bgBtn;

/// 底部渐变
@property (nonatomic, strong) CAGradientLayer * bgBtnGradient;

/// 头像
@property (nonatomic, strong) UIImageView * headerIconV;

/// 昵称
@property (nonatomic, strong) UILabel * nickNameLab;

/// 标识
@property (nonatomic, strong) UIView * signV;

/// 好友数
@property (nonatomic, strong) UIButton * friendBtn;

/// 关注数
@property (nonatomic, strong) UIButton * followBtn;

/// 粉丝数
@property (nonatomic, strong) UIButton * fansBtn;

/// 守护
//@property (nonatomic, strong) UIButton * protectBtn;

// 谁看过我
@property (nonatomic, strong) UIView *visitView;

// 我的背包
@property (nonatomic ,strong) UIButton *knapsackBtn;

/// 分享
@property (nonatomic, strong) UIButton *shareBtn;
@property (nonatomic, strong) UILabel  *shareLb;
/// 贵族
//@property (nonatomic, strong) UIButton * nobleBtn;

/// 家族
//@property (nonatomic, strong) UIButton * familyBtn;

/// 收入
@property (nonatomic, strong) UIButton * incomeBtn;

/// 充值
@property (nonatomic, strong) UIButton * rechargeBtn;

@property (nonatomic, strong) UIButton * editBtn;
@property (nonatomic, strong) UIButton * openNobleBtn;

/// banner
//@property (nonatomic, strong) GCBannerView *bannerView;
/// 四个入口区域容器
@property (nonatomic, strong) UIView *itemsView;

/// 签到
@property (nonatomic, strong) QX9_GCMineSignInView_MY7 *signView;

@property (nonatomic, strong) UIImageView *visitHeadImg;

// vip 标签
@property (nonatomic, strong) UIImageView *vipImg;
@property (nonatomic, weak) UIButton *openVip;

// 毛玻璃效果
@property (nonatomic, weak)UIVisualEffectView *effectView;

@end

@implementation QX9_GCMineHeaderView_MY7

#pragma mark- Data
- (void)setUserInfo:(GCUserModel *)userInfo {
    
   
    if([userInfo.vip isVip]){
        self.vipImg.hidden = NO;
        [self.openVip setTitle:@"续费" forState:UIControlStateNormal];
        self.effectView.hidden = YES;
    }else{
        self.vipImg.hidden = YES;
        [self.openVip setTitle:@"立即开通" forState:UIControlStateNormal];
        
        self.effectView.hidden = (MWCache.user.gender == GCGenderTypeFemale);
    }
    

    //[self updateHeadVisitImgInfo:userInfo];
    
    [self.headerIconV sd_setImageWithURL:[NSURL URLWithString:userInfo.avatar] placeholderImage:PlaceholderImage_Default];
    self.nickNameLab.text = userInfo.nickname;
    
    _nickNameLab.textColor = GCColor_Text1;
    GCSetRedUserName(userInfo, self.nickNameLab);
    
    //添加sign
    BOOL isMale = (userInfo.gender != GCGenderTypeMale)?NO:YES;
    NSMutableArray * signDataArr = [NSMutableArray array];
    //年龄性别
//    [signDataArr addObject:@{@"type":isMale?@(GCSignViewTypeAgeMale):@(GCSignViewTypeAgeFemale),@"value":[NSDate getAgeWithTimeStap:userInfo.birthDay]}];
    if (userInfo.wealth.level > 0) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeRich),@"value": [NSString stringWithFormat:@"%@",@(userInfo.wealth.level)]}];
    }
    if (userInfo.charm.level > 0) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeFavorite),@"value": [NSString stringWithFormat:@"%@",@(userInfo.charm.level)]}];
    }

    if (userInfo.noble) {
        [signDataArr addObject:@{@"type":@(GCSignViewTypeNoble),@"value":NoneNullString(userInfo.noble.name) ,@"iconUrl":userInfo.noble.icon?:@""}];
    }
    
    
    QX9_GCSignView_MY7 * signNext = nil;
    [self.signV.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    for (int i = 0; i < signDataArr.count; i ++) {
        NSDictionary * signDic = signDataArr[i];
        
        QX9_GCSignView_MY7 * signItem = [[QX9_GCSignView_MY7 alloc] init];
        [signItem setDataWithType:[signDic[@"type"] intValue] level:signDic[@"value"] iconUrl:signDic[@"iconUrl"]];
        [self.signV addSubview:signItem];
        [signItem mas_makeConstraints:^(MASConstraintMaker *make) {
            if (signNext) {
                make.left.equalTo(signNext.mas_right).offset(5);
            } else {
                make.left.offset(0);
            }
            make.bottom.offset(0);
        }];
        signNext = signItem;
        
        if (i == (signDataArr.count - 1)) {
            [signItem mas_updateConstraints:^(MASConstraintMaker *make) {
                make.right.offset(-5);
            }];
        }
        
//        [signItem setClickBlk:^(GCSignViewType type) {
//            [weakSelf signClickWithType:type];
//        }];
    }
    
    float vipBgRate = 0.17;
    CGFloat offsetX = 16;
    CGFloat vigImgHeight = (Screen_W-offsetX*2)*vipBgRate;
    
    /*
     if (!userInfo.noble)
    {
        //未开通贵族
        [self.openNobleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.top.equalTo(self.headerIconV.mas_bottom).offset(24);
            make.height.mas_equalTo(vigImgHeight);
        }];
    } else {
        [self.openNobleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.top.equalTo(self.headerIconV.mas_bottom).offset(24);
            make.height.mas_equalTo(0);
        }];
    }*/
    [self.openNobleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.top.equalTo(self.headerIconV.mas_bottom).offset(24);
        make.height.mas_equalTo(vigImgHeight);
    }];
    

    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
}

///// 设置banner数据
//- (void)setBannerInfo:(GCBannerListModel *_Nullable)bannerInfo {
//    self.bannerView.model = bannerInfo;
//    if (bannerInfo.banners.count > 0) {
//        [self.bannerView mas_remakeConstraints:^(MASConstraintMaker *make) {
//            make.top.equalTo(self.itemsView.mas_bottom).offset(10);
//            make.height.mas_equalTo(GCScaleFloat(61));
//            make.left.offset(16);
//            make.right.offset(-16);
//            make.bottom.mas_equalTo(0);
//        }];
//        CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
//        CGFloat width = Screen_W;
//        CGRect frame = self.frame;
//        frame.size.height = height;
//        frame.size.width = width;
//        self.frame = frame;
//    }
//}

/// 其他数据
/// @param myPage 我的
- (void)setOtherInfo:(QX9_GCMyPageModel_MY7 *)myPage {
    [self setBtnTitle:@" 好友" value:myPage.friends btn:self.friendBtn];
    [self setBtnTitle:@" 关注" value:myPage.follow btn:self.followBtn];
    [self setBtnTitle:@" 粉丝" value:myPage.fans btn:self.fansBtn];
    
    [self.visitHeadImg sd_setImageWithURL:[NSURL URLWithString:myPage.beVisitIcon ?: @""]];
   
}

/// 签到数据
/// @param signModel 签到信息模型
- (void)setSignInfo:(QX9_GCSignInTaskListModel_MY7 *)signModel {
    
    if (signModel) {
        self.signView.hidden = NO;
        [self.signView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            make.top.equalTo(self.itemsView.mas_bottom).offset(10);
            make.height.mas_equalTo(97);
            make.bottom.mas_equalTo(0);
        }];
        [self.signView attachData:signModel];
    }else {
        self.signView.hidden = YES;
        [self.signView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            make.top.equalTo(self.itemsView.mas_bottom).offset(0);
            make.height.mas_equalTo(0);
            make.bottom.mas_equalTo(0);
        }];
    }
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    self.height = height;
}


/// 设置按钮的多属性文本
/// @param title 标题
/// @param value 值
/// @param btn 按钮
- (void)setBtnTitle:(NSString *)title value:(int64_t)value btn:(UIButton *)btn {
    NSString * titleStr = title;

    NSString * valueStr =  [NSString getNumWithNum:value];
    NSString * str = [NSString stringWithFormat:@"%@%@",valueStr,titleStr];
    NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text3, NSFontAttributeName:GCFont_GilroyBold(11)} range:NSMakeRange(0, valueStr.length)];
    [attStr addAttributes:@{NSForegroundColorAttributeName:GCColor_Text4, NSFontAttributeName:GCFont_Regular(10)} range:NSMakeRange(valueStr.length, str.length - valueStr.length)];

    [btn setAttributedTitle:attStr forState:UIControlStateNormal];
}


#pragma mark- Init
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        //[self setupView];
    }
    return self;
}

- (instancetype)init {
    
    self = [super init];
    
    if (self) {
        [self setupView];
    }
    return self;
}

//添加 view
- (void)setupView {
    [self addSubview:self.bgBtn];
    [self.bgBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    //view add
    [self addSubview:self.headerIconV];
    [self.headerIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(StatusBar_H + 30);
        make.left.offset(26);
        make.width.height.mas_equalTo(64);
    }];
    self.headerIconV.layer.cornerRadius = 32;
    self.headerIconV.clipsToBounds = YES;
    [self addSubview:self.vipImg];
    [self.vipImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.headerIconV.mas_right).offset(-10);
        make.centerY.equalTo(self.headerIconV.mas_bottom).offset(-10);
        make.height.equalTo(@(25));
        make.width.equalTo(@(26));
    }];
    
    [self addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerIconV.mas_right).offset(16);
        make.centerY.equalTo(self.headerIconV);
        make.height.mas_equalTo(18);
    }];
    
    [self addSubview:self.nickNameLab];
    [self.nickNameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.signV.mas_top).offset(0);
        make.left.equalTo(self.signV);
    }];
    
    [self addSubview:self.editBtn];
    [self.editBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.equalTo(self.nickNameLab);
        make.height.mas_equalTo(22);
    }];
    self.editBtn.layer.cornerRadius = 6;
    self.editBtn.clipsToBounds = YES;
    
    UIButton * editActionBtn = [UIButton new];
    [editActionBtn addTarget:self action:@selector(editAction)  forControlEvents:UIControlEventTouchUpInside];
    editActionBtn.backgroundColor = [UIColor clearColor];
    [self addSubview:editActionBtn];
    [editActionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.center.equalTo(self.editBtn);
        make.height.mas_equalTo(50);
        make.width.equalTo(self.editBtn);
    }];
    
    [self addSubview:self.friendBtn];
    [self.friendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.signV.mas_bottom).offset(0);
        make.left.equalTo(self.signV);
    }];
    
    [self addSubview:self.followBtn];
    [self.followBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.friendBtn);
        make.left.equalTo(self.friendBtn.mas_right).offset(10);
    }];
    
    [self addSubview:self.fansBtn];
    [self.fansBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.friendBtn);
        make.left.equalTo(self.followBtn.mas_right).offset(10);
    }];
    //优先级
    [self.friendBtn setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.followBtn setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.fansBtn setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
////渐变背景
//    UIImageView * headerColorBg = [UIImageView new];
//    headerColorBg.userInteractionEnabled = YES;
//    headerColorBg.contentMode = UIViewContentModeScaleAspectFill;
//    headerColorBg.image = [GCMineModuleService imageNamed:@"mine_header_bg"];
//    [self addSubview:headerColorBg];
//    [headerColorBg mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.right.top.offset(0);
//        make.bottom.equalTo(self.headerIconV.mas_bottom).offset(24);
//    }];
//    [self sendSubviewToBack:headerColorBg];
    
    [self addSubview:self.openNobleBtn];
    [self.openNobleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.headerIconV.mas_bottom).offset(24);
        make.height.mas_equalTo(0);
    }];
    
    [self configVipSubView];
    
    UIView * itemsBg = [UIView new];
    itemsBg.backgroundColor = [UIColor whiteColor];
    itemsBg.layer.cornerRadius = 16;
    itemsBg.clipsToBounds = YES;
    [self addSubview:itemsBg];
    [itemsBg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.openNobleBtn.mas_bottom).offset(10);
        make.height.mas_equalTo(70);
    }];
    
//    NSMutableArray * itemArr = @[self.protectBtn,self.familyBtn,self.incomeBtn,self.rechargeBtn].mutableCopy;
//    NSMutableArray * itemArr = @[self.visitView,self.knapsackBtn,self.rechargeBtn,self.incomeBtn,self.shareBtn].mutableCopy;
    NSMutableArray * itemArr = nil;
    if(GCHasShareOperation == 1){
        itemArr = @[self.visitView,self.knapsackBtn,self.rechargeBtn,self.incomeBtn,self.shareBtn].mutableCopy;
    }else{
        itemArr = @[self.visitView,self.knapsackBtn,self.rechargeBtn,self.incomeBtn].mutableCopy;
    }
    
    if (!MWCache.globalConfig.incomeSwitch) {
        [itemArr removeObject:self.incomeBtn];
    }
    if (GoChat.isAppReviewing) {
        [itemArr removeObject:self.shareBtn];
        _shareBtn = nil;
    }
//    if (MWCache.globalConfig.hideFamily) {
//        [itemArr removeObject:self.familyBtn];
//    }
    
    for (int i =0; i < itemArr.count; i ++) {
        
        if(i == 0){
            
            UIView *visitView = itemArr[i];
            [itemsBg addSubview:visitView];
            
            [visitView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.centerY.offset(0);
                make.height.mas_equalTo(90);
            }];
            
            [self configVisitSubView];
            
        }else{
            UIButton * btn = itemArr[i];
            
            [itemsBg addSubview:btn];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.centerY.offset(0);
                make.height.mas_equalTo(70);
            }];
            [btn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:5.5];
        }
        
        
        
    }
    
    if (_shareBtn) {
        [self.shareBtn addSubview:self.shareLb];
        [self.shareLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.mas_offset(15);
            make.top.mas_offset(9);
            make.size.mas_equalTo(CGSizeMake(30, 10));
        }];
    }
    
    [itemArr mas_distributeViewsAlongAxis:MASAxisTypeHorizontal withFixedSpacing:0 leadSpacing:0 tailSpacing:0];
    self.itemsView = itemsBg;
//    [self addSubview:self.bannerView];
//    [self.bannerView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.offset(16);
//        make.right.offset(-16);
//        make.top.equalTo(self.itemsView.mas_bottom).offset(0);
//        make.height.mas_equalTo(0);
//        make.bottom.mas_equalTo(0);
//    }];
    
    [self addSubview:self.signView];
    [self.signView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.itemsView.mas_bottom).offset(0);
        make.height.mas_equalTo(0);
        make.bottom.mas_equalTo(0);
    }];

    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
    
    [self.friendBtn setTitle: [NSString stringWithFormat:@"好友"] forState:UIControlStateNormal];
    [self.followBtn setTitle: [NSString stringWithFormat:@"关注"] forState:UIControlStateNormal];
    [self.fansBtn setTitle: [NSString stringWithFormat:@"粉丝"] forState:UIControlStateNormal];
    
    
    [MWDataSync addObserver:self event:@"GCUserModel" objectUid:@(MWCache.user.userId).stringValue syncBlock:^(GCUserModel* object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        [self setUserInfo:object];
    }];

    self.backgroundColor = UIColor.clearColor;
}


- (void)configVipSubView
{
    UIView *superView = self.openNobleBtn;
    
    UIImageView *topLeftImg = UIImageView.new;
    topLeftImg.image = [GCMineModuleService imageNamed:@"mine_vip_tips"];
    [superView addSubview:topLeftImg];
    
    UILabel *label = UILabel.new;
    label.text = @"聊天5折、视频8折等8项权限";
    label.font = GCFont(10);
    label.textColor = [UIColor colorWithHexString:@"ab9c94"];
    [superView addSubview:label];
    
    CGFloat imgRate = 8.3;
    CGFloat imgH = 20;
    CGFloat imgW = imgRate * imgH;
    [topLeftImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(superView.mas_centerY).offset(-2);
        make.left.equalTo(superView.mas_left).offset(20);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgW));
    }];
    
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_centerY).offset(2);
        make.left.equalTo(superView.mas_left).offset(20);
        make.height.equalTo(@(15));
    }];
    
    UIButton *openBtn = UIButton.new;
    [openBtn setupGradientViewLeftRightWithColors:@[[UIColor colorWithHexString:@"fef0e5"],[UIColor colorWithHexString:@"ffe0cc"]]];
    openBtn.titleLabel.font = GCFont_Bold(14);
    [openBtn setTitleColor:[UIColor colorWithHexString:@"342118"] forState:UIControlStateNormal];
    [openBtn setTitle:@"立即开通" forState:UIControlStateNormal];
    [openBtn addTarget:self action:@selector(openNobleAction) forControlEvents:UIControlEventTouchUpInside];
    openBtn.layer.cornerRadius = 35/2.0f;
    [superView addSubview:openBtn];
    [openBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(superView.mas_centerY);
        make.right.equalTo(superView.mas_right).offset(-20);
        make.height.equalTo(@(35));
        make.width.equalTo(@(80));
    }];
    
    self.openVip = openBtn;
    
    
    
}


- (void)configVisitSubView
{
    UIView *superView = self.visitView;
    
    UIImageView *quanImg = UIImageView.new;
    [superView addSubview:quanImg];
    quanImg.userInteractionEnabled = YES;
    quanImg.image = [GCMineModuleService imageNamed:@"mine_visit_quan"];
    
    CGFloat imgH = 35;
    [quanImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(superView.mas_centerY).offset(-10);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.width.equalTo(@(imgH));
    }];
    
    
    CGFloat headH = imgH - 8;
    UIImageView *visitHeadImg = UIImageView.new;
    visitHeadImg.frame = CGRectMake(8, 8, headH, headH);
    visitHeadImg.layer.cornerRadius = headH/2.0f;
    visitHeadImg.clipsToBounds = YES;
    visitHeadImg.userInteractionEnabled = YES;
    [quanImg addSubview:visitHeadImg];
    [visitHeadImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(quanImg.mas_centerY);
        make.centerX.equalTo(quanImg.mas_centerX);
        make.height.width.equalTo(@(headH));
    }];
    
    self.visitHeadImg = visitHeadImg;
    
    // 毛玻璃效果
    UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:2]];
    effectView.frame = self.visitHeadImg.bounds;
    self.effectView = effectView;
    [self.visitHeadImg addSubview:effectView];
    
    UIImageView *heartImg = UIImageView.new;
    [superView addSubview:heartImg];
    heartImg.image = [GCMineModuleService imageNamed:@"mine_visit_heart"];
    
    [heartImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(quanImg.mas_centerX);
        make.bottom.equalTo(quanImg.mas_bottom).offset(2);
        make.width.equalTo(@(10));
        make.height.equalTo(@(8));
        
    }];
    
//    UIButton *desBtn = UIButton.new;
//    desBtn.titleLabel.font = GCFont_Regular(11);
//    desBtn.backgroundColor = [UIColor clearColor];
//    [desBtn setTitle:@"谁看过我" forState:UIControlStateNormal];
//    [desBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
//    [superView addSubview:desBtn];
    
    UILabel *desLabel = UILabel.new;
    desLabel.textColor = GCColor_Text1;
    desLabel.textAlignment = NSTextAlignmentCenter;
    desLabel.font =  GCFont_Regular(11);
    desLabel.text = @"谁看过我";
    [superView addSubview:desLabel];
    
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(quanImg.mas_bottom).offset(5);
        make.centerX.equalTo(quanImg.mas_centerX);
        make.height.equalTo(@(14));
    }];
    
    
    
}

- (void)layoutSubviews {
    self.bgBtnGradient.frame = self.bgBtn.bounds;
}



#pragma mark- Event

/// 背景点击
- (void)bgAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeUserInfo);
}
/// 好友
- (void)friendAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeFriend);
}
//关注
- (void)followAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeFollow);
}
//粉丝
- (void)fansAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeFans);
}
//守护
- (void)protectAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeProtect);
}
// 家族
- (void)familyAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeFamily);
}
// 贵族
- (void)nobleAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeNoble);
}
// 背包
- (void)knapsackAction
{
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeKnapsack);
}

// 分享
- (void)shareAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeShare);
}
// 收益
- (void)incomeAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeIncome);
}
//充值
- (void)rechargeAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeRecharge);
}

/// 编辑
- (void)editAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeEdit);
}

/// 开通贵族
- (void)openNobleAction {
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeOpenNoble);
}

- (void)visitHistory
{
    !self.itemModuleClickBlk?:self.itemModuleClickBlk(GCMineHeaderTypeVisitMe);
}

#pragma mark- Getting
- (UIButton *)bgBtn {
    if (!_bgBtn) {
        _bgBtn = [UIButton new];
        
        [_bgBtn addTarget:self action:@selector(bgAction)  forControlEvents:UIControlEventTouchUpInside];
    }
    return _bgBtn;
}

- (UIImageView *)headerIconV {
    if (!_headerIconV) {
        _headerIconV = [[UIImageView alloc] init];
        _headerIconV.backgroundColor = GCColor_Text4;
        _headerIconV.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _headerIconV;
}


- (UIImageView *)vipImg
{
    if(!_vipImg){
        _vipImg = UIImageView.new;
        _vipImg.image = [GCMineModuleService imageNamed:@"vip_personal_tag"];
        _vipImg.hidden = YES;
    }
    return _vipImg;
}

- (UILabel *)nickNameLab {
    if (!_nickNameLab) {
        _nickNameLab = [[UILabel alloc] init];
        _nickNameLab.textColor = GCColor_Text1;
        _nickNameLab.font = GCFont_Semibold(18);
    }
    return _nickNameLab;
}


- (UIView *)signV {
    if (!_signV) {
        _signV = [[UIView alloc] init];
    }
    return _signV;
}


- (UIView *)visitView
{
    if(!_visitView){
        _visitView = UIView.new;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(visitHistory)];
        [_visitView addGestureRecognizer:tap];
        
        //_visitView.backgroundColor = [UIColor redColor];
    }
    return _visitView;
}

- (UIButton *)friendBtn {
    if (!_friendBtn) {
        _friendBtn = [UIButton new];
        
        [_friendBtn addTarget:self action:@selector(friendAction)  forControlEvents:UIControlEventTouchUpInside];
        [_friendBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        _friendBtn.titleLabel.font = GCFont_Regular(10);
    }
    return _friendBtn;
}


- (UIButton *)followBtn {
    if (!_followBtn) {
        _followBtn = [UIButton new];
        
        [_followBtn addTarget:self action:@selector(followAction)  forControlEvents:UIControlEventTouchUpInside];
        [_followBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        _followBtn.titleLabel.font = GCFont_Regular(10);
    }
    return _followBtn;
}


- (UIButton *)fansBtn {
    if (!_fansBtn) {
        _fansBtn = [UIButton new];
        [_fansBtn addTarget:self action:@selector(fansAction)  forControlEvents:UIControlEventTouchUpInside];
        [_fansBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        _fansBtn.titleLabel.font = GCFont_Regular(10);
    }
    return _fansBtn;
}



//- (UIButton *)protectBtn {
//    if (!_protectBtn) {
//        _protectBtn = [UIButton new];
//        [_protectBtn addTarget:self action:@selector(protectAction)  forControlEvents:UIControlEventTouchUpInside];
//        [_protectBtn setImage:[GCMineModuleService imageNamed:@"mine_protect"] forState:UIControlStateNormal];
//        [_protectBtn setTitle:@"守护" forState:UIControlStateNormal];
//        [_protectBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
//        _protectBtn.titleLabel.font = GCFont_Regular(11);
//        [_protectBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
//    }
//    return _protectBtn;
//}

//- (UIButton *)nobleBtn {
//    if (!_nobleBtn) {
//        _nobleBtn = [UIButton new];
//        [_nobleBtn addTarget:self action:@selector(nobleAction)  forControlEvents:UIControlEventTouchUpInside];
//        [_nobleBtn setImage:[GCMineModuleService imageNamed:@"mine_icon_noble"] forState:UIControlStateNormal];
//        [_nobleBtn setTitle:@"贵族" forState:UIControlStateNormal];
//        [_nobleBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
//        _nobleBtn.titleLabel.font = GCFont_Regular(11);
//        [_nobleBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
//    }
//    return _nobleBtn;
//}

- (UIButton *)knapsackBtn {
    if (!_knapsackBtn) {
        _knapsackBtn = [UIButton new];
        [_knapsackBtn addTarget:self action:@selector(knapsackAction)  forControlEvents:UIControlEventTouchUpInside];
        [_knapsackBtn setImage:[GCMineModuleService imageNamed:@"mine_knapsack"] forState:UIControlStateNormal];
        [_knapsackBtn setTitle:@"背包" forState:UIControlStateNormal];
        [_knapsackBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _knapsackBtn.titleLabel.font = GCFont_Regular(11);
        [_knapsackBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
    }
    return _knapsackBtn;
}


- (UIButton *)shareBtn {
    if (!_shareBtn) {
        _shareBtn = [UIButton new];
        [_shareBtn addTarget:self action:@selector(shareAction)  forControlEvents:UIControlEventTouchUpInside];
        [_shareBtn setImage:[GCMineModuleService imageNamed:@"mine_share"] forState:UIControlStateNormal];
        [_shareBtn setTitle:@"分享" forState:UIControlStateNormal];
        [_shareBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _shareBtn.titleLabel.font = GCFont_Regular(11);
        [_shareBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
    }
    return _shareBtn;
}

- (UILabel *)shareLb {
    if (!_shareLb) {
        _shareLb = [[[[[[[UILabel alloc] init] makeText:@"领现金"] makeBackgroundColor:[UIColor colorWithHexString:@"FDAA09"]] makeTextColor:UIColor.whiteColor] makeFont:GCFont_Regular(8)] makeAlignment:(NSTextAlignmentCenter)];
        GCViewRadius(_shareLb, 5);
    }
    return _shareLb;
}

//- (UIButton *)familyBtn {
//    if (!_familyBtn) {
//        _familyBtn = [UIButton new];
//        [_familyBtn addTarget:self action:@selector(familyAction)  forControlEvents:UIControlEventTouchUpInside];
//        [_familyBtn setImage:[GCMineModuleService imageNamed:@"mine_family"] forState:UIControlStateNormal];
//        [_familyBtn setTitle:@"家族" forState:UIControlStateNormal];
//        [_familyBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
//        _familyBtn.titleLabel.font = GCFont_Regular(11);
//        [_familyBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
//    }
//    return _familyBtn;
//}


- (UIButton *)incomeBtn {
    if (!_incomeBtn) {
        _incomeBtn = [UIButton new];
        [_incomeBtn addTarget:self action:@selector(incomeAction)  forControlEvents:UIControlEventTouchUpInside];
        [_incomeBtn setImage:[GCMineModuleService imageNamed:@"mine_income"] forState:UIControlStateNormal];
        [_incomeBtn setTitle:@"收益" forState:UIControlStateNormal];
        [_incomeBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _incomeBtn.titleLabel.font = GCFont_Regular(11);
        [_incomeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
    }
    return _incomeBtn;
}


- (UIButton *)rechargeBtn {
    if (!_rechargeBtn) {
        _rechargeBtn = [UIButton new];
        
        [_rechargeBtn addTarget:self action:@selector(rechargeAction)  forControlEvents:UIControlEventTouchUpInside];
        [_rechargeBtn setImage:[GCMineModuleService imageNamed:@"mine_recharge"] forState:UIControlStateNormal];
        [_rechargeBtn setTitle:@"充值" forState:UIControlStateNormal];
        [_rechargeBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _rechargeBtn.titleLabel.font = GCFont_Regular(11);
        [_rechargeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:10];
    }
    return _rechargeBtn;
}

- (UIButton *)editBtn {
    if (!_editBtn) {
        _editBtn = [UIButton new];
        _editBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.5];
        [_editBtn setTitle:@"编辑资料" forState:UIControlStateNormal];
        [_editBtn addTarget:self action:@selector(editAction)  forControlEvents:UIControlEventTouchUpInside];
        [_editBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _editBtn.titleLabel.font = GCFont_Regular(11);
        _editBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 6, 0, 6);
    }
    return _editBtn;
}
        
 
- (UIButton *)openNobleBtn {
    if (!_openNobleBtn) {
        _openNobleBtn = [UIButton buttonWithType:(UIButtonTypeCustom)];
        //[_openNobleBtn addTarget:self action:@selector(openNobleAction)  forControlEvents:UIControlEventTouchUpInside];
        [_openNobleBtn setBackgroundImage:[GCMineModuleService imageNamed:@"open_noble_bg"] forState:UIControlStateNormal];
        _openNobleBtn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        _openNobleBtn.contentHorizontalAlignment= UIControlContentHorizontalAlignmentFill;
        _openNobleBtn.contentVerticalAlignment = UIControlContentVerticalAlignmentFill;
    }
    return _openNobleBtn;
}
      
//- (GCBannerView *)bannerView {
//    if (!_bannerView) {
//        _bannerView = [[GCBannerView alloc] initWithFrame:CGRectMake(0, 0, Screen_W-32, GCScaleFloat(61))];
//        _bannerView.layer.masksToBounds = YES;
//        _bannerView.layer.cornerRadius = 8.f;
//    }
//    return _bannerView;
//}

- (QX9_GCMineSignInView_MY7 *)signView {
    if (!_signView) {
        _signView = [[QX9_GCMineSignInView_MY7 alloc] init];
        WeakSelf(self);
        _signView.signButtonClick = ^{
            !weakself.itemModuleClickBlk?:weakself.itemModuleClickBlk(GCMineHeaderTypeSignIn);
        };
    }
    return _signView;
}



@end
