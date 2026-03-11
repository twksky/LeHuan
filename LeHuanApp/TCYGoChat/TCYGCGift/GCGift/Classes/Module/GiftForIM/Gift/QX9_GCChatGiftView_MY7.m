//
//  GCChatGiftView.m
//  GCIM
//
//  Created by xqh on 2022/1/28.
//

#import "QX9_GCChatGiftView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCWallet.h>
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/QX9_GCGiftCountSelectView_MY7.h>
#import <GCPublic/GCCommonDatabase.h>

#import <GCGift/QX9_GCSendRedPacketView_MY7.h>
#import <GCGift/GCShitiGiftSentTostView.h>
#import "QX9_GCRedPacket_MY7.h"
#import "QX9_GCChatGfitChooseMemberVC_MY7.h"
#import "QX9_GCChatGiftChooseModel_MY7.h"
#import "QX9_GCGiftComboView_MY7.h"
#import "QX9_GCChatGiftMemCountView_MY7.h"
#import "QX9_GCChatGiftViewModel_MY7.h"
#import "QX9_GCGiftMicMemberView_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "MWCache+Disk.h"
#import "MWCache+Memory.h"
#import "GCUserModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCDataUtils_MY7.h"

@interface QX9_GCChatGiftView_MY7 ()<QX9_GCGiftCountSelectViewDelegate_MY7>

///弹出视图
@property (nonatomic, strong) UIView *containView;
///顶部 送礼、贵族、更多、红包、金币、充值
@property (nonatomic, strong) UIView *topView;
///金币数
@property (nonatomic, strong) UILabel *goldCountLab;
///内容视图
@property (nonatomic, strong) UIView *contentView;
///赠送按钮
@property (nonatomic, strong) UIButton *sendBtn;
///送几个视图
@property (nonatomic, strong) QX9_GCGiftCountSelectView_MY7 *countSelect;
///选择送礼对象按钮
@property (nonatomic, strong) QX9_GCChatGiftMemCountView_MY7 *chooseCountView;

///containView反向view
@property (nonatomic, strong) UIView *tapView;
///containView覆盖层
@property (nonatomic, strong) UIView *coverView;
///分页控制器
@property (nonatomic, strong) UIPageControl *pageCtrl;
///礼物列表
@property (nonatomic, strong) UIView *giftListView;
///选中的礼物
@property (nonatomic, strong) GCGiftModel *giftModel;

@property (nonatomic, strong) UIView *nobleTipsView;

@property (nonatomic, weak) QX9_GCGiftComboView_MY7 *comboBg;

@property (nonatomic, strong) QX9_GCChatGiftViewModel_MY7 *viewModel;

@property (nonatomic, strong) QX9_GCGiftMicMemberView_MY7 *micMemberView;

@property (nonatomic, weak)UIImageView *tipsView;

@property (nonatomic, weak)UIButton *bagsBtn;

///性别选择视图（男专属/女专属）
@property (nonatomic, strong) UIView *genderSelectView;
///男专属按钮
@property (nonatomic, strong) UIButton *maleBtn;
///女专属按钮
@property (nonatomic, strong) UIButton *femaleBtn;
///当前选择的tab类型
@property (nonatomic, assign) GCChatGiftViewCloumnType currentCloumnType;
///底部白色view
@property (nonatomic, strong) UIView *bottomWhiteView;
///父视图引用（用于添加 bottomWhiteView）
@property (nonatomic, weak) UIView *parentView;

@property (nonatomic, assign) int64_t gggggggid;//UEvent_phy_gift_item_impression

@end

@implementation QX9_GCChatGiftView_MY7


/// 女性用户进入「实物礼物」tab 时，默认选中「女专属」
- (void)applyDefaultFemaleGenderSelectionForShitiTabIfNeeded {
    
    NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"tabTypeGender":@(self.viewModel.selectedGenderTab)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_tab_gender_click rtcExt:ext2 targetId:MWCache.user.userId];
    
    if (MWCache.user.gender != GCGenderTypeFemale) {
        return;
    }
    if (self.viewModel.selectedGenderTab == 11) {
        return;
    }
    self.viewModel.selectedGenderTab = 11;

    if (!self.maleBtn || !self.femaleBtn) {
        return;
    }
    
    self.maleBtn.selected = NO;
    self.femaleBtn.selected = YES;
    self.maleBtn.backgroundColor = self.maleBtn.isSelected ? GCColorFromString(@"#FFEBF1") : GCColorFromString(@"#F7F7F7");
    self.femaleBtn.backgroundColor = self.femaleBtn.isSelected ? GCColorFromString(@"#FFEBF1") : GCColorFromString(@"#F7F7F7");
}


- (instancetype)initWithFrame:(CGRect)frame withViewModel:(QX9_GCChatGiftViewModel_MY7 *)viewModel
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor]; // 设置背景色为透明，避免遮挡 bottomWhiteView
        self.viewModel = viewModel;
        if (!viewModel) {
            self.viewModel = [QX9_GCChatGiftViewModel_MY7 new];
        }
        [self bindViewModel];

//        self.reqModel = [GCGiftSendReqModel new];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(receiveWillSuccessSendGift:) name:GCNotification_WillSuccessSendGift object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(hide) name:@"GCNotification_hideSendGiftView" object:nil];
        self.tag = GGChatViewLevel_GiftView;
        [self configSubviews];
    }
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)bindViewModel {
    
    WeakSelf(self);
    [self.KVOController observe:self.viewModel keyPath:GCKeyPath(self.viewModel, goldCoin) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCChatGiftViewModel_MY7 * object, NSDictionary<NSString *,id> * _Nonnull change) {
        weakself.goldCountLab.text = [NSString stringWithFormat:@"%lld",object.goldCoin/100];
    }];
    
    [self.KVOController observe:self.viewModel keyPath:GCKeyPath(self.viewModel, needRefreshCloumn) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCChatGiftViewModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (object.needRefreshCloumn) {
            if (!object.giftArray.count) {
                [weakself showCombo:NO];
            }
            [GCGiftModuleService setChatGiftView:weakself.giftListView ithData:object.giftArray bagType:object.nowBagType];
            weakself.pageCtrl.numberOfPages = ceilf(object.giftArray.count/8.0);
            weakself.pageCtrl.currentPage = 0;
        }
    }];

}

- (void)configSubviews {
    BOOL audioRoom = self.viewModel.conversationType == GCConversationTypeAudioRoom || self.viewModel.conversationType == GCConversationTypePlayAudioRoom;
//    float audioH = self.viewModel.conversationType == GCConversationTypeAudioRoom ? 40 : 0;
    float audioH = audioRoom ? 40 : 0;
    // 基础高度316，如果选择实物礼物tab则增加34高度
    float baseHeight = 316;
    self.containView = [[UIView alloc] initWithFrame:CGRectMake(0, Screen_H, Screen_W, baseHeight + audioH + SafeArea_H)];
    self.containView.backgroundColor = [UIColor whiteColor];
    [self.containView roundCornerRadius:@[@16,@0,@0,@16]];
    [self addSubview:self.containView];
    
    self.tapView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H - self.containView.height)];
    [self addSubview:self.tapView];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tap:)];
    [self.tapView addGestureRecognizer:tap];

    if (audioRoom  /*self.viewModel.conversationType == GCConversationTypeAudioRoom*/) {
        
        self.micMemberView = [[QX9_GCGiftMicMemberView_MY7 alloc] initWithFrame:CGRectMake(6, 6, Screen_W - 12, audioH) withViewModel:self.viewModel];
        WeakSelf(self);
        self.micMemberView.membersChangeHandle = ^(NSArray * _Nonnull members) {
            [weakself showCombo:NO];
        };
        [self.containView addSubview:self.micMemberView];
    }
    
    self.topView = [[UIView alloc] initWithFrame:CGRectMake(0, audioH + 6, Screen_W, 40)];
    self.topView.backgroundColor = [UIColor whiteColor];
    self.topView.userInteractionEnabled = YES; // 确保可以交互
    [self.containView addSubview:self.topView];
    
    // 性别选择视图（初始隐藏，只在实物礼物tab时显示）
    [self configGenderSelectView];
    
    // 确保topView在最上层，这样tab按钮可以正常点击
    [self.containView bringSubviewToFront:self.topView];
    
    // 375/w = 350/h  h   = 350 * w / 375
    self.contentView = [[UIView alloc] initWithFrame:CGRectMake(0, self.topView.maxY, Screen_W, 208)];
//    self.contentView.backgroundColor = [UIColor lightGrayColor];
    [self.containView addSubview:self.contentView];
    
    // coverView需要在contentView之后创建，所以先创建contentView
    // 这里先创建coverView，但约束会在contentView创建后更新
    self.coverView = [[UIView alloc] init];
    self.coverView.hidden = YES;
    self.coverView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.1];
    self.coverView.userInteractionEnabled = NO; // 默认不拦截事件，只在需要时启用
    UITapGestureRecognizer *coverTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(coverTap:)];
    [self.coverView addGestureRecognizer:coverTap];
    [self.containView addSubview:self.coverView];
    // 确保coverView在topView和genderSelectView之下，这样tab按钮可以正常点击
    [self.containView sendSubviewToBack:self.coverView];

    [self configTopView];
    [self configContentView];
    [self configBottomView];
    
    // 配置底部白色view
    [self configBottomWhiteView];
    
    // 设置coverView约束，只覆盖contentView区域，不覆盖topView和genderSelectView
    [self.coverView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.containView);
        make.top.equalTo(self.contentView.mas_top);
        make.bottom.equalTo(self.containView);
    }];
    // 确保coverView在底层，不会阻挡topView和genderSelectView
    [self.containView sendSubviewToBack:self.coverView];
    
    [self showSendGiftTips];
}
///初始化上部分视图
- (void)configTopView {
    NSArray *btnTitleArray = @[@"送礼",@"实物礼物",@"VIP",@"背包",@"更多"];
    for (int i = 0; i < btnTitleArray.count ;i ++) {
        UIButton *btn = [UIButton new];
        btn.tag = i;
        [btn setTitle:btnTitleArray[i] forState:UIControlStateNormal];
        btn.titleLabel.font = i == 0 ? GCFont_Semibold(12) : GCFont_Regular(12);
        [btn setTitleColor:GCColor_Red forState:UIControlStateSelected];
        [btn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [btn addTarget:self action:@selector(btnActionTap:) forControlEvents:UIControlEventTouchUpInside];
        [self.topView addSubview:btn];
        if([btnTitleArray[i] isEqualToString:@"背包"]){
            self.bagsBtn = btn;
        }
        
        btn.selected = i == 0;
        if(i == 0){
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.topView).offset(14+(38)*i);
                make.width.mas_equalTo(38);
                make.height.mas_equalTo(21);
                make.centerY.equalTo(self.topView);
            }];
        }else if(i == 1){
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.topView).offset(14+(38)*i);
                make.width.mas_equalTo(38+24);
                make.height.mas_equalTo(21);
                make.centerY.equalTo(self.topView);
            }];
        }else{
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.topView).offset(14+(38)*i+24);
                make.width.mas_equalTo(38);
                make.height.mas_equalTo(21);
                make.centerY.equalTo(self.topView);
            }];
        }
    }
    
    UIButton *rechargeBtn = [UIButton new];
    [rechargeBtn setTitle:@"充值" forState:UIControlStateNormal];
    [rechargeBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    rechargeBtn.titleLabel.font = GCFont_Regular(12);
    rechargeBtn.backgroundColor = [GCColor_Red colorWithAlphaComponent:.1];
    [rechargeBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
    __weak typeof(self) weakSelf = self;
    [rechargeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        //充值
        [weakSelf goRecharge];
    }];
    [self.topView addSubview:rechargeBtn];
    
    [rechargeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.width.mas_equalTo(36);
        make.height.mas_equalTo(22);
        make.centerY.equalTo(self.topView);
    }];
    
    self.goldCountLab = [UILabel new];
    self.goldCountLab.text = @"0";
    self.goldCountLab.font = GCFont_GilroyRegular(11);
    self.goldCountLab.textColor = GCColor_Text3;
    [self.topView addSubview:self.goldCountLab];
    UITapGestureRecognizer *tapGold = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goRecharge)];
    self.goldCountLab.userInteractionEnabled = YES;
    [self.goldCountLab addGestureRecognizer:tapGold];
    [self.goldCountLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(rechargeBtn.mas_left).offset(-10);
        make.centerY.equalTo(self.topView);
    }];
    
    UIImageView *iconImgV = [UIImageView new];
    iconImgV.image = [GCIMModuleService imageNamed:@"im_chat_gift_gold"];
    [self.topView addSubview:iconImgV];
    [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.goldCountLab.mas_left).offset(-1);
        make.centerY.equalTo(self.topView);
        make.width.height.mas_equalTo(10);
    }];
    
    [self requestHasBags];
}

///配置性别选择视图
- (void)configGenderSelectView {
    self.genderSelectView = [[UIView alloc] initWithFrame:CGRectMake(0, self.topView.maxY, Screen_W, 34)];
    self.genderSelectView.backgroundColor = [UIColor whiteColor];
    self.genderSelectView.hidden = YES; // 初始隐藏
    self.genderSelectView.userInteractionEnabled = YES; // 允许交互
    [self.containView addSubview:self.genderSelectView];
    // 确保topView在genderSelectView之上，这样tab按钮可以正常点击
    [self.containView bringSubviewToFront:self.topView];
    
    // 男专属按钮
    self.maleBtn = [UIButton new];
    [self.maleBtn setTitle:@"男专属" forState:UIControlStateNormal];
    self.maleBtn.titleLabel.font = GCFont_Regular(12);
    // 选中状态：字体颜色#ED4171，背景颜色#FFEBF1
    [self.maleBtn setTitleColor:GCColorFromString(@"#ED4171") forState:UIControlStateSelected];
    // 未选中状态：字体颜色#999999，背景颜色#F7F7F7
    [self.maleBtn setTitleColor:GCColorFromString(@"#999999") forState:UIControlStateNormal];
    self.maleBtn.backgroundColor = GCColorFromString(@"#FFEBF1"); // 选中状态背景色
    [self.maleBtn roundCornerRadius:9 borderWidth:0 borderColor:nil];
    self.maleBtn.selected = YES; // 默认选中
    self.maleBtn.tag = 1;
    [self.maleBtn addTarget:self action:@selector(genderBtnAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.genderSelectView addSubview:self.maleBtn];
    
    // 女专属按钮
    self.femaleBtn = [UIButton new];
    [self.femaleBtn setTitle:@"女专属" forState:UIControlStateNormal];
    self.femaleBtn.titleLabel.font = GCFont_Regular(12);
    // 选中状态：字体颜色#ED4171，背景颜色#FFEBF1
    [self.femaleBtn setTitleColor:GCColorFromString(@"#ED4171") forState:UIControlStateSelected];
    // 未选中状态：字体颜色#999999，背景颜色#F7F7F7
    [self.femaleBtn setTitleColor:GCColorFromString(@"#999999") forState:UIControlStateNormal];
    self.femaleBtn.backgroundColor = GCColorFromString(@"#F7F7F7"); // 未选中状态背景色
    [self.femaleBtn roundCornerRadius:9 borderWidth:0 borderColor:nil];
    self.femaleBtn.selected = NO;
    self.femaleBtn.tag = 11;
    [self.femaleBtn addTarget:self action:@selector(genderBtnAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.genderSelectView addSubview:self.femaleBtn];
    
    // 布局：按钮宽度52，高度18，圆角9，中间间距8
    [self.maleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.genderSelectView).offset(16);
        make.centerY.equalTo(self.genderSelectView).offset(-5);
        make.width.mas_equalTo(52);
        make.height.mas_equalTo(18);
    }];
    
    [self.femaleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.maleBtn.mas_right).offset(8);
        make.centerY.equalTo(self.genderSelectView).offset(-5);
        make.width.mas_equalTo(52);
        make.height.mas_equalTo(18);
    }];
}

///性别按钮点击事件
- (void)genderBtnAction:(UIButton *)sender {
    if (sender.isSelected) {
        return; // 已选中，不处理
    }
    
    // 更新选中状态
    self.maleBtn.selected = (sender.tag == 1);
    self.femaleBtn.selected = (sender.tag == 11);
    
    NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"tabTypeGender":@(sender.tag)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_tab_gender_click rtcExt:ext2 targetId:MWCache.user.userId];
    
    // 更新背景色和字体颜色
    // 选中状态：背景颜色#FFEBF1，字体颜色#ED4171
    // 未选中状态：背景颜色#F7F7F7，字体颜色#999999
    self.maleBtn.backgroundColor = self.maleBtn.isSelected ? GCColorFromString(@"#FFEBF1") : GCColorFromString(@"#F7F7F7");
    self.femaleBtn.backgroundColor = self.femaleBtn.isSelected ? GCColorFromString(@"#FFEBF1") : GCColorFromString(@"#F7F7F7");
    
    // 更新ViewModel的selectedGenderTab
    self.viewModel.selectedGenderTab = sender.tag;
    
    // 更新显示的礼物数组（该方法内部会设置needRefreshCloumn = YES来触发刷新）
    [self.viewModel updateShitiGiftArrayByGender];
}

- (void)configContentView {
    WeakSelf(self);
    self.giftListView = [GCGiftModuleService getChatGiftViewWithFrame:self.contentView.bounds scrollIndex:^(NSInteger index) {
        weakself.pageCtrl.currentPage = index;
    } selectGift:^(GCGiftModel *model) {
        if (weakself.giftModel.gId != model.gId) {
            [weakself showCombo:NO];
        }
        weakself.giftModel = model;
        weakself.countSelect.giftType = (int)model.type;
        
        if (model.type == GCGiftTypeShiti) {
            if (self.gggggggid != model.gId) {
                NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"giftId":@(model.gId)};
                [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_item_impression rtcExt:ext targetId:self.viewModel.conversationId];
                self.gggggggid = model.gId;
            }
        }
        
    }];
    [self.contentView addSubview:self.giftListView];
}

- (void)configBottomWhiteView {
    self.bottomWhiteView = [[UIView alloc] init];
    self.bottomWhiteView.backgroundColor = [UIColor whiteColor];
    // 先不添加到视图，等 showInView 时添加到父视图
}

- (void)updateBottomWhiteViewFrame {
    if (!self.bottomWhiteView || !self.parentView) {
        return;
    }
    
    // 确保 bottomWhiteView 已添加到父视图
    if (!self.bottomWhiteView.superview) {
        [self.parentView addSubview:self.bottomWhiteView];
        [self.parentView bringSubviewToFront:self.bottomWhiteView];
    }
    
    // bottomWhiteView 高度是 34，top 紧贴 containView 的可见底部（不包含 SafeArea_H），宽度和 containView 一样
    // 这样它会在赠送按钮下面，盖住灰色的位置
    // self 的 frame 是 view.bounds，所以 self 在 parentView 中的位置是 (0, 0)
    // containView 是 self 的子视图，需要将 containView 的 frame 转换到 parentView
    CGRect containViewFrameInParent = [self convertRect:self.containView.frame toView:self.parentView];
    
    // containView 的高度包含了 SafeArea_H，所以它的实际底部在 Screen_H
    // 但 bottomWhiteView 应该在屏幕内，应该紧贴 containView 的可见底部（不包含 SafeArea_H）
    // 所以 bottomWhiteView 的 y 应该是 containView 的底部减去 SafeArea_H
    CGFloat containViewBottomY = containViewFrameInParent.origin.y + containViewFrameInParent.size.height;
    CGFloat bottomWhiteViewY = containViewBottomY - SafeArea_H;
    
    self.bottomWhiteView.frame = CGRectMake(containViewFrameInParent.origin.x, bottomWhiteViewY, containViewFrameInParent.size.width, 34);
}

- (void)configBottomView {

    [self.pageCtrl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(self.contentView.mas_bottom).offset(6);
        make.height.mas_equalTo(6);
    }];
    
    //不被覆盖，直接添加到父视图
    // 使用AutoLayout约束，相对于containView底部固定距离
    self.sendBtn = [UIButton new];
    [self.sendBtn setTitle:@"赠送" forState:UIControlStateNormal];
    [self.sendBtn setBackgroundColor:GCColor_Red];
    self.sendBtn.titleLabel.font = GCFont_Regular(16);
    [self.sendBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
    [self.sendBtn addTarget:self action:@selector(sendGift:) forControlEvents:UIControlEventTouchUpInside];
    [self.containView addSubview:self.sendBtn];
    
    [self.sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.containView).offset(-16);
        make.bottom.equalTo(self.containView).offset(-10 - SafeArea_H);
        make.width.mas_equalTo(80);
        make.height.mas_equalTo(34);
    }];

    [self.countSelect mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.sendBtn.mas_left).offset(-10);
        make.centerY.equalTo(self.sendBtn.mas_centerY);
    }];
}

- (void)showCombo:(BOOL)isShow {
    
    float sendBtnValue = 1.0;
    if (isShow) {
        sendBtnValue = 0.01;
    }
    if (isShow) {
        WeakSelf(self);
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_StartSendGiftCombo object:weakself.viewModel.reqModel];
        self.comboBg = [QX9_GCGiftComboView_MY7 showGiftComboViewWithReqModel:self.viewModel.reqModel type:GCGiftComboViewType_Normal frame:CGRectMake(self.width - 18 - 74, self.containView.height - 74 - SafeArea_H, 74, 74) inView:self.containView complete:^(BOOL isSuccess) {
            if (isSuccess) {
                [weakself showCombo:NO];
            }
        }];
    } else {
//        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_EndSendGiftCombo object:nil];
        if (self.comboBg) [self.comboBg hide];
    }
    [self.sendBtn.layer removeAllAnimations];
    [UIView animateWithDuration:.2 animations:^{
        self.sendBtn.transform = CGAffineTransformMakeScale(sendBtnValue, sendBtnValue);
    } completion:^(BOOL finished) {

    }];
}

///点击背景，
- (void)tap:(UITapGestureRecognizer *)tapGes {
    CGPoint tapPoint = [tapGes locationInView:self];
    if (!CGRectContainsPoint(self.containView.frame, tapPoint)) {
        if (_countSelect) {
            [CATransaction setDisableActions:YES];
            [_countSelect hideTableView];
            [CATransaction commit];

        }
        [self hide];
    }
}

- (void)coverTap:(UITapGestureRecognizer *)tapGes {
    if (_countSelect) {
        [_countSelect hideTableView];
    }
}


#pragma mark - 接受礼物发送成功通知

- (void)receiveWillSuccessSendGift:(NSNotification *)noti {
    GCGiftModel *model = noti.object;
    if (!model) {
        return;
    }
    if(model.bagType == GCGiftBagTypeMyBag) {///刷新背包礼物数量
        [self.viewModel loadGiftDataWithType:GCChatGiftViewCloumnType_Bag isRefresh:YES];
        return;
    }
    ///刷新金币
    [self.viewModel updateGold];
}


#pragma mark -

- (void)showNobleTip:(BOOL)isShow {
    if (!(self.viewModel.conversationType == GCConversationTypeChat || self.viewModel.conversationType == GCConversationTypeGroupChat)) {
        return;
    }
    
    if (MWCache.user.noble.nobleId > 0) {
        if (_nobleTipsView) {
            [self.nobleTipsView removeFromSuperview];
            _nobleTipsView = nil;
        }
        return;
    }
    if (!isShow) {
        self.nobleTipsView.y =  isShow ? self.containView.y - 50 : self.containView.y;
        self.nobleTipsView.alpha = isShow ? 1.0 : 0.0;
        [self.nobleTipsView.superview sendSubviewToBack:self.nobleTipsView];
    } else {
        [UIView animateWithDuration:.2 delay:0.0 options:UIViewAnimationOptionCurveEaseInOut animations:^{
            self.nobleTipsView.y =  isShow ? self.containView.y - 50 : self.containView.y;
            self.nobleTipsView.alpha = isShow ? 1.0 : 0.0;
            if (!isShow) {
                [self.nobleTipsView.superview sendSubviewToBack:self.nobleTipsView];
            } else {
                [self.nobleTipsView.superview bringSubviewToFront:self.nobleTipsView];
            }
        } completion:^(BOOL finished) {
            
        }];
    }
    
}

///按钮选中，其他按钮重置
- (void)selectTopButton:(NSInteger)tag {
    if (tag > 3) {
        return;
    }
    if (tag == 1) {
        // tabTypeGender: 1 男礼物tab，11 女礼物tab（当前逻辑：实物礼物tab下的性别切换）
        NSNumber *tabTypeGender = self.viewModel.selectedGenderTab == GCGenderTypeMale ? @(1) : @(11);
        NSDictionary *ext = @{
            @"gender": MWCache.user.gender == GCGenderTypeMale ? @(1) : @(11),
            @"tabTypeGender": tabTypeGender
        };
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_tab_click rtcExt:ext targetId:self.viewModel.conversationId];
    }
    if (tag == 2) {
        [self showNobleTip:YES];
    }else{
        [self showNobleTip:NO];
    }
    for (UIButton *btn in self.topView.subviews) {
        if (btn && [btn isKindOfClass:UIButton.class]) {
            btn.selected = (btn.tag == tag);
            btn.titleLabel.font = btn.isSelected ?  GCFont_Semibold(12) : GCFont_Regular(12);
        }
    }
}

- (void)btnActionTap:(UIButton *)sender {
    [self selectTopButton:sender.tag];
    NSString *btnName = @"";
    switch (sender.tag) {
        case 0:
            self.currentCloumnType = GCChatGiftViewCloumnType_Normal;
            [self.viewModel loadGiftDataWithType:GCChatGiftViewCloumnType_Normal isRefresh:NO];
            btnName = @"送礼";
            [self updateGenderSelectViewVisibility:NO];
            break;
            
        case 1:
            // 仅在从其他tab切换到「实物礼物」时应用默认选中，避免重复点同一tab时覆盖用户手动选择
            if (self.currentCloumnType != GCChatGiftViewCloumnType_Shiti) {
                [self applyDefaultFemaleGenderSelectionForShitiTabIfNeeded];
            }
            self.currentCloumnType = GCChatGiftViewCloumnType_Shiti;
            [self.viewModel loadGiftDataWithType:GCChatGiftViewCloumnType_Shiti isRefresh:NO];
            btnName = @"实物礼物";
            [self updateGenderSelectViewVisibility:YES];
            break;
            
        case 2:
            self.currentCloumnType = GCChatGiftViewCloumnType_Noble;
            [self.viewModel loadGiftDataWithType:GCChatGiftViewCloumnType_Noble isRefresh:NO];
            btnName = @"贵族";
            [self updateGenderSelectViewVisibility:NO];
            break;
        case 3:
            self.currentCloumnType = GCChatGiftViewCloumnType_Bag;
            [self.viewModel loadGiftDataWithType:GCChatGiftViewCloumnType_Bag isRefresh:NO];
            btnName = @"背包";
            [self updateGenderSelectViewVisibility:NO];
            break;
            
        case 4:
            [self showMoreGift];
            btnName = @"更多";
            [self updateGenderSelectViewVisibility:NO];
            break;
            
        case 5:
            [self showRedPacket];
            btnName = @"红包";
            [self updateGenderSelectViewVisibility:NO];
            break;

        default:
            break;
    }
    
    NSString *strAction = GCTrack_qxapp_GiftMenu_button_click_onchat;
    if (self.viewModel.conversationType == GCConversationTypeGroupChat) {
        strAction = GCTrack_qxapp_GiftMenu_button_click_group;
    }
}

///更新性别选择视图的显示/隐藏状态
- (void)updateGenderSelectViewVisibility:(BOOL)show {
    BOOL audioRoom = self.viewModel.conversationType == GCConversationTypeAudioRoom || self.viewModel.conversationType == GCConversationTypePlayAudioRoom;
    float audioH = audioRoom ? 40 : 0;
    float baseHeight = 316;
    float genderViewHeight = show ? 34 : 0;
    
    // 保存当前底部y坐标
    CGFloat currentBottomY = self.containView.maxY;
    
    // 更新性别选择视图的显示状态
    self.genderSelectView.hidden = !show;
    
    // 更新contentView的位置
    if (show) {
        self.contentView.frame = CGRectMake(0, self.topView.maxY + 34, Screen_W, 208);
    } else {
        self.contentView.frame = CGRectMake(0, self.topView.maxY, Screen_W, 208);
    }
    
    // 更新containView的高度和位置，保持底部y坐标不变
    CGFloat newHeight = baseHeight + genderViewHeight + audioH + SafeArea_H;
    CGFloat newY = currentBottomY - newHeight;
    self.containView.frame = CGRectMake(self.containView.x, newY, Screen_W, newHeight);
    
    // 更新底部白色view的位置（会自动添加到父视图如果还没有添加）
    [self updateBottomWhiteViewFrame];
    
    // 更新tapView（上半部分蒙层）的高度，使其与containView高度之和等于屏幕高度
    // tapView高度 = 屏幕高度 - containView高度
    // 这样当containView变高34时，tapView会减少34，两者之和始终等于屏幕高度
    self.tapView.height = Screen_H - newHeight;
    
    // 更新nobleTipsView的Y轴位置，使其始终相对于containView的顶部位置
    // 当containView高度变化时，nobleTipsView的Y轴也需要相应更新
    if (_nobleTipsView) {
        BOOL isShowing = self.nobleTipsView.alpha > 0;
        self.nobleTipsView.y = isShowing ? self.containView.y - 50 : self.containView.y;
    }
    
    // 确保层级关系正确：topView和genderSelectView在最上层，coverView在它们之下
    // 这样即使coverView显示，也不会阻挡tab按钮的点击
    [self.containView sendSubviewToBack:self.coverView];
    if (show) {
        [self.containView bringSubviewToFront:self.genderSelectView];
    }
    [self.containView bringSubviewToFront:self.topView];
    
    // 确保coverView的userInteractionEnabled在不需要时是NO，避免阻挡点击
    // coverView只在countSelect显示时才需要交互
    if (!self.countSelect || self.countSelect.hidden) {
        self.coverView.userInteractionEnabled = NO;
    }
    
    // 强制更新布局，确保coverView的约束正确应用
    [self.containView layoutIfNeeded];
}

///点击更多
- (void)showMoreGift {
    
    NSMutableArray *ids = [NSMutableArray new];
    if (self.viewModel.conversationType == GCConversationTypeChat) {
        int64_t reciveId = self.viewModel.reciverId ?: self.viewModel.conversationId;
        [ids addObject:@(reciveId)];
    } else if (self.viewModel.conversationType == GCConversationTypeAudioRoom || self.viewModel.conversationType == GCConversationTypePlayAudioRoom) {
        for (GCGiftMicUser *member in self.viewModel.selectMembers) {
            [ids addObject:@(member.userId)];
        }
    } else {
        for (GCFamilyMemberModel *member in self.viewModel.selectMembers) {
            [ids addObject:@(member.info.userId)];
        }
    }
    WeakSelf(self);
    if (!ids.count) {
        MWToast.showMsg(@"请先选择送礼对象！").autoHideFinished(^{
            if (weakself.viewModel.conversationType == GCConversationTypeGroupChat) {
                [weakself chooseMembers];
            }
        });
        return;
    }
    UIViewController *vc = [GCGiftModuleService getGiftStoreViewControllerWithParam:nil sendGift:^(GCGiftModel *model, NSUInteger count) {
        [weakself.viewModel requestSendGift:model count:(int32_t)count complete:^(BOOL isSuccess) {
            if (isSuccess) {
                [weakself showCombo:YES];
                [GoChat.currentVc.navigationController popViewControllerAnimated:YES];
                [weakself hide];
            }
        }];
        weakself.countSelect.count = count;
    }];
    [self pushViewController:vc];
}

///点击红包
- (void)showRedPacket {
    if ([GCRtcModuleService isCallVcFullScreen]) {
        MWToast.showMsg(@"红包功能暂不可用，给ta送个礼物吧～");
        return;
    }
//    WeakSelf(self);
    [QX9_GCSendRedPacketView_MY7 showWithType:self.viewModel.conversationType conversationId:self.viewModel.conversationId inView:self.superview complete:^(BOOL isSuccess) {
        if (isSuccess) {
//            [weakself hide];
        }
    }];
    [self hide];
}
///点击赠送
- (void)sendGift:(UIButton *)sender {
    
    if (self.giftModel.type == GCGiftTypeShiti) {
        
        WeakSelf(self);
        NSDictionary * param = @{
        };
        [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            if (response.isSuccess) {
                
                NSMutableArray<NSString *> *greeting = [NSMutableArray array];
                
                for (NSString *str in response.data[@"greeting"]) {
                    [greeting addObject:str];
                }
                
                //这里打开弹出GCShitiGiftSentTostView
                GCShitiGiftSentTostView *toastView = [[GCShitiGiftSentTostView alloc] init];
                
                NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1)};
                [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_send rtcExt:ext targetId:self.viewModel.conversationId];
                
                toastView.greeting = greeting;
                toastView.model = self.giftModel;
                toastView.okBlock = ^{
                    
//                    self.chatBar.barHeaderView.realGiftBot = YES;
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RealGiftBot object:nil];
                    
                    NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
                    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_send rtcExt:ext targetId:self.viewModel.conversationId];
                    self.giftModel.greeting = toastView.model.greeting;
                    [self.viewModel requestSendGift:self.giftModel count:1 complete:^(BOOL isSuccess) {
                        if (isSuccess) {
                            if (self.giftModel.type == GCGiftTypeShiti) {
                                NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(3)};
                                [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_send rtcExt:ext targetId:self.viewModel.conversationId];
                                [weakself showCombo:NO];
                            }else{
                                [weakself showCombo:YES];
                            }
                        }
                    }];
                };
                
                [toastView showInView:self.viewController.view];
                
            } else {
                MWToast.showMsg(response.msg);
            }
        }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_realGiftList)] SOCKET];
        
        return;
    }
    WeakSelf(self);
    [self.viewModel requestSendGift:self.giftModel count:(int32_t)self.countSelect.count complete:^(BOOL isSuccess) {
        if (isSuccess) {
            if (self.giftModel.type == GCGiftTypeShiti) {
                [weakself showCombo:NO];
            }else{
                [weakself showCombo:YES];
            }
        }
    }];
}

- (void)goRecharge {
    //充值
    NSString *strAction = GCTrack_qxapp_GiftMenu_button_click_onchat;
    if (self.viewModel.conversationType == GCConversationTypeGroupChat) {
        strAction = GCTrack_qxapp_GiftMenu_button_click_group;
    }
    UIViewController * vc = [GCMineModuleService getRechangeViewController];;
    [self pushViewController:vc];
}

- (void)goOpenNoble {
    UIViewController * vc = [GCMineModuleService getNobleCenterViewController];
    [self pushViewController:vc];
}

- (void)chooseMembers {
    NSString *strAction = GCTrack_qxapp_GiftMenu_button_click_onchat;
    if (self.viewModel.conversationType == GCConversationTypeGroupChat) {
        strAction = GCTrack_qxapp_GiftMenu_button_click_group;
    }

    QX9_GCChatGfitChooseMemberVC_MY7 *vc = QX9_GCChatGfitChooseMemberVC_MY7.new;
    NSMutableArray *chooseModels = [NSMutableArray new];
    NSSortDescriptor *rank = [NSSortDescriptor sortDescriptorWithKey:@"joinTime" ascending:YES];
    //数据重新按照rank字段的值进行升序排列
    NSArray *sortArray = [[self.viewModel.allMembers sortedArrayUsingDescriptors:@[rank]] mutableCopy];
    self.viewModel.allMembers = sortArray.copy;
    for (GCFamilyMemberModel *member in self.viewModel.allMembers) {
        QX9_GCChatGiftChooseModel_MY7 *model = QX9_GCChatGiftChooseModel_MY7.new;
        model.member = member;
        for (GCFamilyMemberModel *selectMem in self.viewModel.selectMembers) {
            if (selectMem == member) {
                model.select = YES;
                break;
            }
        }
        [chooseModels addObject:model];
    }
    vc.allMembers = chooseModels.mutableCopy;
    __weak typeof(self) weakSelf = self;
    vc.selectMembersHandle = ^(NSArray * _Nonnull members) {
        [weakSelf showCombo:NO];
        weakSelf.viewModel.selectMembers = members.mutableCopy;
        if (!weakSelf.viewModel.reciverInMember && weakSelf.viewModel.reciverId != weakSelf.viewModel.conversationId) {
            GCFamilyMemberModel *model = [GCFamilyMemberModel new];
            GCUserModel *reciver = [GCDatabase getUserWithId:weakSelf.viewModel.reciverId];
            if (!reciver) {
                reciver = [GCUserModel new];
                reciver.userId = weakSelf.viewModel.reciverId;
            }
            model.info = reciver;
            [weakSelf.viewModel.selectMembers insertObject:model atIndex:0];
        }

        [weakSelf.chooseCountView attachWithIcons:members];
        [weakSelf.viewController.navigationController popViewControllerAnimated:YES];
    };
    
    [self pushViewController:vc];
}


#pragma mark -

- (void)hide {
    [self hiddenTipsView];
    
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    if (_nobleTipsView) {
        self.nobleTipsView.alpha = 0;
    }
    self.countSelect.count = 1;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.y = Screen_H;
        [self updateBottomWhiteViewFrame];
    } completion:^(BOOL finished) {
        // 移除 bottomWhiteView
        if (self.bottomWhiteView && self.bottomWhiteView.superview) {
            [self.bottomWhiteView removeFromSuperview];
        }
        self.hidden = YES;
        [self removeFromSuperview];
    }];
}


- (void)showInView:(UIView *)view {
    // 保存父视图引用
    self.parentView = view;
        
    if (self.viewLevel > 0) {
        // viewLevel > 0 的情况，self 已经在父视图上了
    } else {
        if (self.isHidden) {
            self.hidden = NO;
        } else {
            [view addSubview:self];
        }
        [view bringSubviewToFront:self];
    }
    
    // 将 bottomWhiteView 添加到父视图，确保在最上层（无论 viewLevel 是多少都要添加）
    if (self.bottomWhiteView) {
        if (!self.bottomWhiteView.superview) {
            [view addSubview:self.bottomWhiteView];
        }
        [view bringSubviewToFront:self.bottomWhiteView];
        [self updateBottomWhiteViewFrame];
    }

    if (self.viewModel.conversationType == GCConversationTypeGroupChat) {
        [self.chooseCountView attachWithIcons:[self.viewModel defaultSelectMembers]];
    }
    
    float h = self.containView.height;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.y -= h;
        [self updateBottomWhiteViewFrame];
    } completion:^(BOOL finished) {
        // 确保 bottomWhiteView 在最上层
        if (self.bottomWhiteView && self.bottomWhiteView.superview) {
            [self.parentView bringSubviewToFront:self.bottomWhiteView];
        }
    }];
    NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_panel_show rtcExt:ext targetId:self.viewModel.conversationId];
    if (self.viewModel.tabIndex == 1) {
//        [self selectTopButton:1];
        UIButton *btn = [UIButton new];
        btn.tag = 1;
        [self btnActionTap:btn];
    } else {
        // 默认选择第一个tab（送礼）
        self.currentCloumnType = GCChatGiftViewCloumnType_Normal;
        [self updateGenderSelectViewVisibility:NO];
    }
}


+ (void)showWithReciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type roomId:(int64_t)roomId familyMembers:(NSArray *_Nullable)members inView:(UIView *)view  {
    QX9_GCChatGiftViewModel_MY7 *viewModel = [QX9_GCChatGiftViewModel_MY7 new];
    viewModel.conversationId = conversationId;
    viewModel.conversationType = type;
    viewModel.reciverId = reciverId;
//    viewModel.roomId = roomId;
    viewModel.tabIndex = roomId;
    viewModel.allMembers = members;
    QX9_GCChatGiftView_MY7 *giftView = [[QX9_GCChatGiftView_MY7 alloc] initWithFrame:view.bounds withViewModel:viewModel];
    [view addSubview:giftView];
    [giftView showInView:view];
    [giftView.viewModel loadDefaultData];
}

+ (void)showAudioRoomWithModel:(GCRoomMode)roomModel roomId:(int64_t)roomId reciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type micUsers:(NSArray *)members inView:(UIView *)view {
    QX9_GCChatGiftViewModel_MY7 *viewModel = [QX9_GCChatGiftViewModel_MY7 new];
    viewModel.conversationId = conversationId;
    viewModel.conversationType = type;
    viewModel.reciverId = reciverId;
    viewModel.roomId = roomId;
    viewModel.allMembers = members;
    viewModel.roomModel = roomModel;
    QX9_GCChatGiftView_MY7 *giftView = [[QX9_GCChatGiftView_MY7 alloc] initWithFrame:view.bounds withViewModel:viewModel];
    giftView.viewLevel = 2001;
    [view addSubview:giftView];
    [giftView showInView:view];
    [giftView.viewModel loadDefaultData];
}


// 视频聊天界面送礼物
+ (void)showRtcClientWithReciverId:(int64_t)reciverId conversationId:(int64_t)conversationId conversationType:(GCConversationType)type roomId:(int64_t)roomId familyMembers:(NSArray *_Nullable)members inView:(UIView *)view
{
    QX9_GCChatGiftViewModel_MY7 *viewModel = [QX9_GCChatGiftViewModel_MY7 new];
    viewModel.conversationId = conversationId;
    viewModel.conversationType = type;
    viewModel.reciverId = reciverId;
    viewModel.roomId = roomId;
    viewModel.allMembers = members;
    viewModel.fromType = GCChatGiftViewFromType_VideoChat;
    QX9_GCChatGiftView_MY7 *giftView = [[QX9_GCChatGiftView_MY7 alloc] initWithFrame:view.bounds withViewModel:viewModel];
    [view addSubview:giftView];
    [giftView showInView:view];
    [giftView.viewModel loadDefaultData];
}

#pragma mark - 页面跳转
- (void)pushViewController:(UIViewController *)viewController {
    
    [GCRtcModuleService animateCallVcToFloatView];
    if (self.viewController.presentingViewController && self.viewController.beingDismissed) {
        UIViewController *pushVc = self.viewController.presentingViewController;
        if ([pushVc isKindOfClass:UITabBarController.class]) {
            pushVc = [(UITabBarController *)pushVc selectedViewController];
        }
        if (![pushVc isKindOfClass:UINavigationController.class]) {
            pushVc = pushVc.navigationController;
        }
        // 如果正在通话控制器，需要收起通话页面再push
        [(UINavigationController *)pushVc pushViewController:viewController animated:YES];
    } else {
        // 不在通话控制器，直接跳
        [self.viewController.navigationController pushViewController:viewController animated:YES];
    }
    [self showCombo:NO];
}


#pragma mark - GCGiftCountSelectViewDelegate

- (void)listViewDidShow {
    self.coverView.hidden = NO;
    self.coverView.userInteractionEnabled = YES; // 允许交互，用于点击关闭
//    self.tapView.userInteractionEnabled = NO;
    self.coverView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.1];
    _countSelect.backgroundColor = GCColorFromString(@"#F7F7F8");
    // 确保层级关系：coverView在底层，topView和genderSelectView在最上层
    // 这样即使coverView显示，也不会阻挡tab按钮的点击
    [self.containView sendSubviewToBack:self.coverView];
    if (!self.genderSelectView.hidden) {
        [self.containView bringSubviewToFront:self.genderSelectView];
    }
    [self.containView bringSubviewToFront:self.topView];
    [self.containView bringSubviewToFront:self.sendBtn];
    [self.containView bringSubviewToFront:_countSelect];
    
    NSString *strAction = GCTrack_qxapp_GiftMenu_button_click_onchat;
    if (self.viewModel.conversationType == GCConversationTypeGroupChat) {
        strAction = GCTrack_qxapp_GiftMenu_button_click_group;
    }

}

- (void)listViewDidHidden {
    self.coverView.hidden = YES;
    self.coverView.userInteractionEnabled = NO; // 隐藏时禁用交互
//    self.tapView.userInteractionEnabled = YES;
    _countSelect.backgroundColor = GCColorFromString(@"#F3F3F5");
}

- (void)inputViewWillShow {
    self.tapView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.6];
    self.tapView.height = Screen_H;
//    self.tapView.userInteractionEnabled = NO;
}

- (void)inputViewWillHidden {
    [CATransaction setDisableActions:YES];
    self.tapView.backgroundColor = [UIColor clearColor];
    self.tapView.height = Screen_H - self.containView.height;
//    self.tapView.userInteractionEnabled = YES;
    [CATransaction commit];
}

- (void)didInputCustomNum:(NSString *)text {
    WeakSelf(self);
    [self.viewModel requestSendGift:self.giftModel count:(int32_t)[text intValue] complete:^(BOOL isSuccess) {
        if (isSuccess) {
            [weakself showCombo:YES];
        }
    }];
}

#pragma mark - lazy


- (QX9_GCGiftCountSelectView_MY7 *)countSelect {
    if (!_countSelect) {
        _countSelect = [[QX9_GCGiftCountSelectView_MY7 alloc] init];
        _countSelect.delegate = self;
//        _countSelect.backgroundColor = UIColor.whiteColor;
        _countSelect.layer.cornerRadius = 8.f;
        _countSelect.backgroundColor = GCColorFromString(@"#F3F3F5");
        _countSelect.count = 1;
        _countSelect.useAutoData = YES;
        _countSelect.ensureBtnName = @"赠送";
        [self.containView addSubview:_countSelect];
        WeakSelf(self);
        [self.KVOController observe:_countSelect keyPath:GCKeyPath(_countSelect, count) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCGiftCountSelectView_MY7 *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
            if (object.count != weakself.viewModel.reqModel.count) {
                [weakself showCombo:NO];
            }
        }];
    }
    return _countSelect;
}
- (UIPageControl *)pageCtrl {
    if (!_pageCtrl) {
        _pageCtrl = [[UIPageControl alloc] init];
        _pageCtrl.pageIndicatorTintColor = GCColorFromStringA(@"#2F2F31", .1);
        _pageCtrl.currentPageIndicatorTintColor = GCColorFromStringA(@"#2F2F31", .3);
        _pageCtrl.enabled = NO;
        [self.containView addSubview:_pageCtrl];
    }
    return _pageCtrl;
}

- (QX9_GCChatGiftMemCountView_MY7 *)chooseCountView {
    if (!_chooseCountView) {
        _chooseCountView = [QX9_GCChatGiftMemCountView_MY7 new];
        _chooseCountView.backgroundColor = GCColorFromString(@"#F7F7F8");
        [_chooseCountView roundCornerRadius:8 borderWidth:0 borderColor:nil];
        _chooseCountView.userInteractionEnabled = YES;
        [self.containView addSubview:_chooseCountView];
        [_chooseCountView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.centerY.equalTo(self.countSelect.mas_centerY);
            make.height.mas_equalTo(32);
        }];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(chooseMembers)];
        [_chooseCountView addGestureRecognizer:tap];
    }
    return _chooseCountView;
}

- (UIView *)nobleTipsView {
    if (!_nobleTipsView) {
        _nobleTipsView = [[UIView alloc] initWithFrame:CGRectMake(8, self.containView.y, Screen_W-16, 40)];
        _nobleTipsView.backgroundColor = [UIColor clearColor];
        [self addSubview:_nobleTipsView];
        
        UIImageView *leftBgImgv = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, Screen_W-16-81, _nobleTipsView.height)];
        leftBgImgv.clipsToBounds = YES;
        [leftBgImgv setImage:[GCGiftModuleService imageNamed:@"gift_noble_toptip"]];
        [_nobleTipsView addSubview:leftBgImgv];
        
        UIButton *rightBg = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W-16 - 91, 0, 91, _nobleTipsView.height)];
        rightBg.backgroundColor = [UIColor clearColor];
        [rightBg roundCornerRadius:@[@0,@0,@10,@10]];
        [rightBg setBackgroundImage:[GCGiftModuleService imageNamed:@"gift_noble_toptip_r"] forState:UIControlStateNormal];
        [rightBg addTarget:self action:@selector(goOpenNoble) forControlEvents:UIControlEventTouchUpInside];
        [_nobleTipsView addSubview:rightBg];
        
        
        UIImageView *openImgV = [[UIImageView alloc] initWithFrame:CGRectMake(13, 14, 52, 12)];
        openImgV.image = [GCGiftModuleService imageNamed:@"gift_noble_toptip_open"];
        [rightBg addSubview:openImgV];
        
        UIImageView *arrowImgV = [[UIImageView alloc] initWithFrame:CGRectMake(openImgV.maxX +2, 12, 16, 16)];
        arrowImgV.image = [GCGiftModuleService imageNamed:@"gift_noble_toptip_arrow"];
        [rightBg addSubview:arrowImgV];

        UIImageView *labImgV = [[UIImageView alloc] initWithFrame:CGRectMake(18, 0, 45, 40)];
        [labImgV setImage:[GCGiftModuleService imageNamed:@"gift_noble_toptipLab"]];
        labImgV.contentMode = UIViewContentModeCenter;
        [_nobleTipsView addSubview:labImgV];
        
        UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(labImgV.maxX +8 , 0, 145, 40)];
        lab.text = @"成为VIP，开启您的荣耀之旅";
        lab.font = GCFont_Regular(11);
        lab.textColor = GCColorFromString(@"836B5D");
        [_nobleTipsView addSubview:lab];
        
    }
    return _nobleTipsView;
}



- (void)showSendGiftTips
{
    BOOL show = [[NSUserDefaults standardUserDefaults] boolForKey:@"showSendGiftTips"];
    if(show) return;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self sendGiftTipsView:@"视频体验卡可免费通话60s" appdendView:self.sendBtn withSuperView:self];
    });
}

- (void)sendGiftTipsView:(NSString *)text
                  appdendView:(UIView *)appdendView
                withSuperView:(UIView *)superView
{
   
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showSendGiftTips"];
    [[NSUserDefaults standardUserDefaults] synchronize];
    
    [appdendView layoutIfNeeded];
    
    
    
    
    float rate = 212.0f/47.0f;
    CGFloat mainRate = 110.0f/142.0f;
    
    CGFloat bgViewH = 30;
    CGFloat bgViewW = rate *bgViewH;
    
    UIView *windowView = superView;
    //UIView *windowView = self.chatVm;
    
    CGRect appdendRect = [appdendView.superview convertRect:appdendView.frame toView:windowView];
    
    CGFloat container_Y = CGRectGetMinY(appdendRect) -bgViewH - 10;
    
    CGFloat container_X = Screen_W - bgViewW- 10;
    
    CGFloat mianH = mainRate*bgViewH;

    UIImageView *bgImgV = UIImageView.new;
    bgImgV.userInteractionEnabled = YES;
    bgImgV.frame = CGRectMake(container_X, container_Y, bgViewW, bgViewH);
    bgImgV.image = [GCGiftModuleService imageNamed:@"gift_tips_bg"];
    [windowView addSubview:bgImgV];
    _tipsView = bgImgV;
    
    UILabel *desLabel = UILabel.new;
    [bgImgV addSubview:desLabel];
    desLabel.font = GCFont(12);
    desLabel.textColor = GCColor_Text1;
    desLabel.textAlignment = NSTextAlignmentCenter;
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(bgImgV);
        make.height.equalTo(@(mianH));
    }];
    desLabel.text = @"送我,小嘴更甜哦~";
    
    UITapGestureRecognizer *coverTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hiddenTips:)];
    [bgImgV addGestureRecognizer:coverTap];
}


- (void)hiddenTips:(UITapGestureRecognizer *)tapGes
{
    UIImageView *container = (UIImageView *)tapGes.view;
    [container removeFromSuperview];
    container = nil;
}

- (void)hiddenTipsView
{
    if(_tipsView){
        _tipsView.hidden = YES;
        [_tipsView removeFromSuperview];
    }
}


#pragma mark - 显示背包礼物

- (void)requestHasBags
{
    WeakSelf(self);
    [self.viewModel hasGiftBagscomplete:^(BOOL hasBags) {
        if(hasBags){
            [weakself showBagPromptView];
        }
       
    }];
}

- (void)showBagPromptView
{
    [self.containView layoutIfNeeded];
    
    CGRect bagsBtnFrame = self.bagsBtn.frame;
    
    
    CGRect bagsRect =  [self.bagsBtn.superview convertRect:bagsBtnFrame toView:self.containView];
    
    UIImageView *prompImg = UIImageView.new;
    prompImg.image = [GCGiftModuleService imageNamed:@"gift_no_given_tips"];
    CGFloat imgH = 20;
    CGFloat imgW = 53;
    
    CGFloat top = CGRectGetMinY(bagsRect) + 5;
    
    CGFloat right = CGRectGetMaxX(bagsRect) ;
    
    [self.containView addSubview:prompImg];
    [prompImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.containView.mas_top).offset(top);
        make.right.equalTo(self.containView.mas_left).offset(right);
        make.width.equalTo(@(imgW));
        make.height.equalTo(@(imgH));
    }];
    
    
    UIImageView *dotImg = UIImageView.new;
    dotImg.backgroundColor = [UIColor colorWithHexString:@"#FF2525"];
    GCViewRadius(dotImg, 2.5);
    [self.containView addSubview:dotImg];
    [dotImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(prompImg.mas_bottom).offset(0);
        make.right.equalTo(prompImg.mas_right).offset(-4);
        make.width.equalTo(@(5));
        make.height.equalTo(@(5));
    }];
    
    
}


@end

