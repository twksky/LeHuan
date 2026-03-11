//
//  GCHotChatTaskViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//

#import "QX9_GCHotChatTaskViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCHotChatCompoundViewController_MY7.h"
#import "QX9_GCHotChatEntranceViewController_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "MWAlerter+IM.h"
#import "QX9_GCHotChatCompondModel_MY7.h"

@interface QX9_GCHotChatTaskViewController_MY7 ()
//背景
@property (nonatomic, strong) UIImageView *bgView;
//背景图
@property (nonatomic, strong) UIImageView *entranceBgView;
//合成tab
@property (nonatomic, strong) UIButton *tabCompoundBtn;
//使用tab
@property (nonatomic, strong) UIButton *tabEntranceBtn;
//查看记录
@property (nonatomic, strong) UIButton *viewRecordBtn;
//查看规则
@property (nonatomic, strong) UIButton *viewRuleBtn;
//安全区域底部颜色块
@property (nonatomic, strong) UIView *bottomColorView;
//合成控制器
@property (nonatomic, strong) QX9_GCHotChatCompoundViewController_MY7 *compoundCtl;
//使用能量控制器
@property (nonatomic, strong) QX9_GCHotChatEntranceViewController_MY7 *entranceCtl;
//唤醒成功动画
@property (nonatomic, strong) MOAnimationView *wakeupSuccessAnimationView;
@end

@implementation QX9_GCHotChatTaskViewController_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view的布局和初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    self.hidesNavigationBar = YES;
    CGFloat height = GCScaleFloat(538) + SafeArea_H;
    [self.view addSubview:self.entranceBgView];
    [self.entranceBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(GCScaleFloat(16));
        make.left.right.mas_equalTo(0);
        make.height.mas_equalTo(GCScaleFloat(522));
    }];
    [self.view addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(GCScaleFloat(16));
        make.left.right.mas_equalTo(0);
        make.height.mas_equalTo(GCScaleFloat(522));
    }];
    [self.view addSubview:self.tabCompoundBtn];
    [self.tabCompoundBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(GCScaleFloat(131), GCScaleFloat(53)));
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(GCScaleFloat(37));
    }];
    [self.view addSubview:self.tabEntranceBtn];
    [self.tabEntranceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(GCScaleFloat(131), GCScaleFloat(53)));
        make.top.mas_equalTo(0);
        make.right.mas_equalTo(-GCScaleFloat(37));
    }];
    [self.view addSubview:self.viewRuleBtn];
    [self.viewRuleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(34, 34));
        make.right.mas_equalTo(-12);
        make.top.mas_equalTo(GCScaleFloat(118));
    }];
    [self.view addSubview:self.viewRecordBtn];
    [self.viewRecordBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(34, 34));
        make.right.equalTo(self.viewRuleBtn.mas_left).offset(-10);
        make.top.mas_equalTo(GCScaleFloat(118));
    }];
    if (SafeArea_H > 0) {
        [self.view insertSubview:self.bottomColorView belowSubview:self.bgView];
        [self.bottomColorView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(0);
            make.height.mas_equalTo(50);
            make.top.mas_equalTo(height-50);
        }];
    }
    [self setTabSelectIndex:0];
    [self.view addSubview:self.wakeupSuccessAnimationView];
    [self.wakeupSuccessAnimationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(GCScaleFloat(16));
        make.left.right.mas_equalTo(0);
        make.height.mas_equalTo(GCScaleFloat(522));
    }];
}

- (void)bindData {
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(doWakeupSuccessAnimation) name:GCNotification_DidCompoundEnergy object:nil];
    self.compoundCtl.jump2VCHandler = self.jump2VCHandler;
    @weakify(self);
    self.compoundCtl.changeBackgroundImageHandler = ^(NSString * _Nonnull url) {
        @strongify(self);
        [self.bgView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(url)] placeholderImage:[GCIMModuleService imageNamed:@"hotchat_bg_compound"]];
    };
}

/// 执行唤醒成功动画
- (void)doWakeupSuccessAnimation {
    @weakify(self);
    [self.wakeupSuccessAnimationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
        @strongify(self);
        self.wakeupSuccessAnimationView.hidden = YES;
    }];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.05 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.wakeupSuccessAnimationView.hidden = NO;
    });
}

#pragma mark - Public

/// 计算view的坐标
+ (CGRect)calculateFrame {
    CGFloat height = GCScaleFloat(538) + SafeArea_H;
    CGRect frame = CGRectMake(0, Screen_H - height, Screen_W, height);
    return frame;
}

- (void)setTabSelectIndex:(NSInteger)index {
    if (index == 0) {
        [self selectCompoundTabAction];
    } else if (index == 1) {
        [self selectEntranceTabAction];
    }
}

#pragma mark - Action

/// 合成tab点击
- (void)selectCompoundTabAction {
    if (self.tabCompoundBtn.selected) {
        return;
    }
    self.tabCompoundBtn.selected = YES;
    self.tabEntranceBtn.selected = NO;
    self.bgView.hidden = NO;
    self.entranceBgView.hidden = YES;
    self.tabCompoundBtn.transform = CGAffineTransformIdentity;
    self.tabEntranceBtn.transform = CGAffineTransformScale(self.tabEntranceBtn.transform, 85 / 131.0, 35/53.0);
    self.bottomColorView.backgroundColor = [UIColor colorWithHexString:@"#1B124F"];
    [self.entranceCtl.view removeFromSuperview];
    [self.entranceCtl removeFromParentViewController];
    [self.view insertSubview:self.compoundCtl.view belowSubview:self.viewRuleBtn];
    [self addChildViewController:self.compoundCtl];
}

/// 互动tab点击事件
- (void)selectEntranceTabAction {
    if (self.tabEntranceBtn.selected) {
        return;
    }
    [self.compoundCtl cacheCurrentAnimationView];
    self.tabEntranceBtn.selected = YES;
    self.tabCompoundBtn.selected = NO;
    self.bgView.hidden = YES;
    self.entranceBgView.hidden = NO;
    self.tabEntranceBtn.transform = CGAffineTransformIdentity;
    self.tabCompoundBtn.transform = CGAffineTransformScale(self.tabEntranceBtn.transform, 85 / 131.0, 35/53.0);
    self.bottomColorView.backgroundColor = [UIColor colorWithHexString:@"#450A73"];
    [self.compoundCtl removeFromParentViewController];
    [self.compoundCtl.view removeFromSuperview];
    [self.view insertSubview:self.entranceCtl.view belowSubview:self.viewRuleBtn];
    [self addChildViewController:self.entranceCtl];
}

/// 查看规则事件
- (void)viewRuleAction {
    GCLog(@"点击-查看规则");
    [MWAlerter alertIMEnergyRegularViewWithImageUrl: self.compoundCtl.config.energyRule];
}

/// 查看记录事件
- (void)viewRecordAction {
    GCLog(@"点击-查看记录");
    [MWAlerter alertIMEnergyRecordView];
    
}

#pragma mark - Getter

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCIMModuleService imageNamed:@"hotchat_bg_compound"];
        _bgView.contentMode = UIViewContentModeScaleToFill;
    }
    return _bgView;
}

- (UIImageView *)entranceBgView {
    if (!_entranceBgView) {
        _entranceBgView = [[UIImageView alloc] init];
        _entranceBgView.image = [GCIMModuleService imageNamed:@"hotchat_bg_entrance"];
        _entranceBgView.contentMode = UIViewContentModeScaleToFill;
        _entranceBgView.hidden = YES;
    }
    return _entranceBgView;
}

- (UIButton *)tabCompoundBtn {
    if (!_tabCompoundBtn) {
        _tabCompoundBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _tabCompoundBtn.backgroundColor = UIColor.clearColor;
        [_tabCompoundBtn setImage:[GCIMModuleService imageNamed:@"hotchat_icon_compound"] forState:UIControlStateNormal];
        [_tabCompoundBtn addTarget:self action:@selector(selectCompoundTabAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _tabCompoundBtn;
}

- (UIButton *)tabEntranceBtn {
    if (!_tabEntranceBtn) {
        _tabEntranceBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_tabEntranceBtn setImage:[GCIMModuleService imageNamed:@"hotchat_icon_entrance"] forState:UIControlStateNormal];
        _tabEntranceBtn.backgroundColor = UIColor.clearColor;
        [_tabEntranceBtn addTarget:self action:@selector(selectEntranceTabAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _tabEntranceBtn;
}

- (UIButton *)viewRecordBtn {
    if (!_viewRecordBtn) {
        _viewRecordBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _viewRecordBtn.backgroundColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.2];
        _viewRecordBtn.layer.cornerRadius = 17.0f;
        [_viewRecordBtn addTarget:self action:@selector(viewRecordAction) forControlEvents:UIControlEventTouchUpInside];
        UILabel *textLabel = [[UILabel alloc] init];
        textLabel.font = GCFont_Regular(10);
        textLabel.text = @"能量\n记录";
        textLabel.textColor = UIColor.whiteColor;
        textLabel.backgroundColor = UIColor.clearColor;
        textLabel.numberOfLines = 2;
        textLabel.textAlignment = NSTextAlignmentCenter;
        textLabel.lineBreakMode = NSLineBreakByWordWrapping;
        [_viewRecordBtn addSubview:textLabel];
        [textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(_viewRecordBtn);
        }];
    }
    return _viewRecordBtn;
}

- (UIButton *)viewRuleBtn {
    if (!_viewRuleBtn) {
        _viewRuleBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_viewRuleBtn setTitle:@"规则" forState:UIControlStateNormal];
        [_viewRuleBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _viewRuleBtn.titleLabel.font = GCFont_Regular(10);
        _viewRuleBtn.backgroundColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.2];
        _viewRuleBtn.layer.cornerRadius = 17.0f;
        [_viewRuleBtn addTarget:self action:@selector(viewRuleAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _viewRuleBtn;
}

- (UIView *)bottomColorView {
    if (!_bottomColorView) {
        _bottomColorView = [[UIView alloc] init];
        _bottomColorView.backgroundColor = [UIColor colorWithHexString:@"#1B124F"];
    }
    return _bottomColorView;
}

- (QX9_GCHotChatCompoundViewController_MY7 *)compoundCtl {
    if (!_compoundCtl) {
        _compoundCtl = [[QX9_GCHotChatCompoundViewController_MY7 alloc] init];
        _compoundCtl.view.frame = CGRectMake(0, GCScaleFloat(69-7), Screen_W, self.view.bounds.size.height-GCScaleFloat(69-7));
    }
    return _compoundCtl;
}

- (QX9_GCHotChatEntranceViewController_MY7 *)entranceCtl {
    if (!_entranceCtl) {
        _entranceCtl = [[QX9_GCHotChatEntranceViewController_MY7 alloc] init];
        _entranceCtl.conversation = self.conversation;
        _entranceCtl.view.frame = CGRectMake(0, GCScaleFloat(69-7), Screen_W, self.view.bounds.size.height-GCScaleFloat(69+7));
        WeakSelf(self);
        _entranceCtl.clickCallAndVideoClosePageActionHandler = ^{
            StrongSelf(self);
            !self.closePageHandler ?: self.closePageHandler();
            GCLog(@"关闭弹窗");
        };
    }
    return _entranceCtl;
}

- (MOAnimationView *)wakeupSuccessAnimationView {
    if (!_wakeupSuccessAnimationView) {
        _wakeupSuccessAnimationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
        bundle = [NSBundle bundleWithURL:url];
        [_wakeupSuccessAnimationView makeAnimationWithName:@"im_hotchat_wakeup_success" subdirectory:@"Json" bundle:bundle];
        _wakeupSuccessAnimationView.hidden = YES;
    }
    return _wakeupSuccessAnimationView;
}

@end
