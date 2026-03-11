//
//  GCMomentViewController.m
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCMomentViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCMomentPublishView_MY7.h"
#import "QX9_GCMomentListViewController_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCMomentPublishManager_MY7.h"
#import <GCPublic/GCApi+Moment.h>
#import "QX9_GCMomentNotificationModel_MY7.h"
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import "QX9_GCMomentNotifyViewController_MY7.h"
#import <GCPublic/GCUnreadService.h>
#import "GCMomentDefines.h"

@interface QX9_GCMomentViewController_MY7 ()<AFPageClientDelegate>
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
//发布入口
@property (nonatomic, strong) QX9_GCMomentPublishView_MY7 *publishView;
//动态入口
@property (nonatomic, strong) UIButton *rightBtn;
//角标
@property (nonatomic, strong) UILabel *badgeView;
//红点相关信息
@property (nonatomic, strong) GCMomentNotificationMark *markInfo;
//头部背景
@property (nonatomic, strong) UIImageView *headerBgView;
@end

@implementation QX9_GCMomentViewController_MY7

- (void)dealloc {
    [self removeObserverBlocks];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setupViews];
    [self bindData];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    [self getNotificationInfo];
    AFPageItem *item = [self.pageClient selectedItem];
    if (!item) {
        return;
    }
    QX9_GCMomentListViewController_MY7 *ctl = (QX9_GCMomentListViewController_MY7 *)item.childViewController;
    [ctl refreshIfNeed];
    // 检查视频推荐弹窗
    [GoChat.globalService alertFateVideoRecommendIfNeeded];
}

/// view布局相关初始化
- (void)setupViews {
    [self.view addSubview:self.headerBgView];
    [self.headerBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.mas_equalTo(0);
        make.height.mas_equalTo(162);
    }];
    [self configPageClient];
    [self.view addSubview:self.publishView];
    [self.publishView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(44, 44));
        make.right.mas_equalTo(-12);
        make.bottom.mas_equalTo(-12);
    }];
}

/// 数据初始化和绑定
- (void)bindData {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(selectTheSameCityList) name:GCNotification_MomentJump2TheSameCityList object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(recieveMomentNotify) name:GCNotification_RecieveMomentNotify object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(recieveAttentionMomentNew) name:GCNotification_RecieveAttentionMomentNew object:nil];
    @weakify(self);
    [self addObserverBlockForKeyPath:GCKeyPath(self, markInfo) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        GCMomentNotificationMark *model = (GCMomentNotificationMark *)newVal;
        self.badgeView.hidden = !model.hasUnread;
        self.badgeView.text = @(model.count).stringValue;
        CGFloat width = 0;
        if (model.count < 10) {
            width = 14;
        } else if (model.count < 100) {
            width = 20;
        } else {
            self.badgeView.text = @"99+";
            width = 26;
        }
        [self.badgeView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(width);
        }];
#ifdef ENABLE_THE_SAME_CITY
        [self.pageClient reloadBadgeAtIndex:2];
#else
        [self.pageClient reloadBadgeAtIndex:1];
#endif
        [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMomentNotify badgeType:model.count ? GCBadgeTypeNumber : GCBadgeTypeNone num:model.count];
        GCBadgeType unreadType = GCBadgeTypeNone;
        if (model.hasRedDot) {
            unreadType = GCBadgeTypeRedDot;
        }
        [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMomentAttention badgeType:unreadType num:0];
    }];
    GCUnreadNode *notifyNode = [[GCUnreadService shareInstance] getCacheNodeWithBusinessType:GCUnreadBusinessTypeMomentNotify];
    GCUnreadNode *attentionNode = [[GCUnreadService shareInstance] getCacheNodeWithBusinessType:GCUnreadBusinessTypeMomentAttention];
    GCMomentNotificationMark *markInfo = [GCMomentNotificationMark new];
    markInfo.hasUnread = notifyNode.num > 0;
    markInfo.count = notifyNode.num;
    markInfo.hasRedDot = attentionNode.type == GCBadgeTypeRedDot;
    self.markInfo = markInfo;
}

- (void)getNotificationInfo {
    @weakify(self);
    [[[[self.api makeDataClass:GCMomentNotificationMark.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCMomentNotificationMark *model = (GCMomentNotificationMark *)response.data;
        self.markInfo = model;
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] getMomentNotifyInfoWithUserId:MWCache.user.userId];
}

/// 配置pageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.insets = UIEdgeInsetsMake(0, 10, 0, 0);
    configuration.itemSpace = 20;
    configuration.backgroundColor = UIColor.clearColor;
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    UITableView *tableView = [self.pageClient performSelector:@selector(tableView)];
    tableView.scrollEnabled = NO;
    tableView.allowsSelection = NO;
    tableView.backgroundColor = UIColor.clearColor;
    self.pageClient.backgroundColor = UIColor.clearColor;
    [self.pageClient reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UICollectionView *collectionView = [self.pageClient performSelector:@selector(collectionView)];
        collectionView.allowsSelection = NO;;
    });

}

/// 切换到同城tab
- (void)selectTheSameCityList {
    [self.pageClient setSelectedIndex:0 animated:YES];
}

/// 收到新的动态通知
- (void)recieveMomentNotify {
    GCMomentNotificationMark *markInfo = [GCMomentNotificationMark new];
    markInfo.hasUnread = YES;
    markInfo.count = self.markInfo.count + 1;
    markInfo.hasRedDot = self.markInfo.hasRedDot;
    self.markInfo = markInfo;
}

/// 收到新的关注动态更新通知
- (void)recieveAttentionMomentNew {
    GCMomentNotificationMark *markInfo = [GCMomentNotificationMark new];
    markInfo.hasUnread = self.markInfo.hasUnread;
    markInfo.count = self.markInfo.count;
    markInfo.hasRedDot = YES;
    self.markInfo = markInfo;
}

- (void)rightAction {
    QX9_GCMomentNotifyViewController_MY7 *ctl = [QX9_GCMomentNotifyViewController_MY7 new];
    [self.navigationController pushViewController:ctl animated:YES];
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
#ifdef ENABLE_THE_SAME_CITY
    return 3;
#else
    return 2;
#endif
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
#ifdef ENABLE_THE_SAME_CITY
    switch (index) {
        case 0: {
            GCMomentListViewController *ctl = GCMomentListViewController.new;
            ctl.type = GCMomentListTypeTheSameCity;
            item.childViewController = ctl;
            item.content = @"同城";
        }
            break;
        case 1: {
            GCMomentListViewController *ctl = GCMomentListViewController.new;
            ctl.type = GCMomentListTypeRecommend;
            item.childViewController = ctl;
            item.content = @"全部";
        }
            break;
        case 2: {
            GCMomentListViewController *ctl = GCMomentListViewController.new;
            ctl.type = GCMomentListTypeAttention;
            item.childViewController = ctl;
            @weakify(self);
            ctl.didRefreshHandler = ^{
                @strongify(self);
                [self cleanAttentionRedDot];
            };
            item.content = @"关注";
        }
            break;
    }
#else
    switch (index) {
        case 0: {
            QX9_GCMomentListViewController_MY7 *ctl = QX9_GCMomentListViewController_MY7.new;
            ctl.type = GCMomentListTypeRecommend;
            item.childViewController = ctl;
            item.content = @"全部";
        }
            break;
        case 1: {
            QX9_GCMomentListViewController_MY7 *ctl = QX9_GCMomentListViewController_MY7.new;
            ctl.type = GCMomentListTypeAttention;
            item.childViewController = ctl;
            @weakify(self);
            ctl.didRefreshHandler = ^{
                @strongify(self);
                [self cleanAttentionRedDot];
            };
            item.content = @"关注";
        }
            break;
    }
#endif
    
    return item;
}

/// 自定义头部菜单栏的rightView
- (UIView *)rightViewForSegmentInPageClient:(AFPageClient *)pageClient {
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 42, 30)];
    [view addSubview:self.rightBtn];
    [view addSubview:self.badgeView];
    [self.rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(30, 30));
        make.centerY.mas_equalTo(0);
        make.left.mas_equalTo(0);
    }];
    [self.badgeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.rightBtn.mas_top).offset(2);
        make.height.mas_equalTo(14);
        make.width.mas_equalTo(14);
        make.left.equalTo(self.rightBtn.mas_right).offset(-11);
    }];
    return view;
}

/// 返回item的角标
- (AFPageItemBadge *)pageClient:(AFPageClient *)pageClient badgeForItemAtIndex:(NSInteger)index {
#ifdef ENABLE_THE_SAME_CITY
    NSInteger targetIndex = 2;
#else
    NSInteger targetIndex = 1;
#endif
    if (self.markInfo.hasRedDot && index == targetIndex) {
        AFPageItemBadge *item = [AFPageItemBadge new];
        item.content = @"";
        item.offset = CGPointMake(-5, 10);
        item.backgroundColor = [UIColor colorWithHexString:@"#FF56A7"];
        return item;
    }
    return nil;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
#ifdef ENABLE_THE_SAME_CITY
    if (index == 2) {
        [self cleanAttentionRedDot];
    }
    NSString *name = @[@"同城",@"全部",@"关注"][index];
    AFPageItem *item = [pageClient itemAtIndex:index];
    GCMomentListViewController *ctl = (GCMomentListViewController *)item.childViewController;
    [ctl refreshIfNeed];
#else
    if (index == 1) {
        [self cleanAttentionRedDot];
    }
    NSString *name = @[@"全部",@"关注"][index];
    AFPageItem *item = [pageClient itemAtIndex:index];
    QX9_GCMomentListViewController_MY7 *ctl = (QX9_GCMomentListViewController_MY7 *)item.childViewController;
    [ctl refreshIfNeed];
#endif
}

- (void)cleanAttentionRedDot {
    //清除红点
    if (!self.markInfo.hasRedDot) {
        return;
    }
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        self.markInfo.hasRedDot = NO;
#ifdef ENABLE_THE_SAME_CITY
        [self.pageClient reloadBadgeAtIndex:2];
#else
        [self.pageClient reloadBadgeAtIndex:1];
#endif
        [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMomentAttention badgeType:GCBadgeTypeNone num:0];
    }] makeFailureHandler:^(MWResponseModel *response) {
        
    }] clearAttentionMomentRedDot];
}

#pragma mark - Getter

- (QX9_GCMomentPublishView_MY7 *)publishView {
    if (!_publishView) {
        _publishView = [[QX9_GCMomentPublishView_MY7 alloc] initWithFrame:CGRectZero];
        @weakify(self);
        _publishView.clickHandler = ^{
            @strongify(self);
            
            [self alertAuthentication];
            //[[GCMomentPublishManager shareInstance] startByPickImagesFromVC:self];
        };
    }
    return _publishView;
}

- (UIButton *)rightBtn {
    if (!_rightBtn) {
        _rightBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_rightBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_notify"] forState:UIControlStateNormal];
        [_rightBtn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _rightBtn;
}

- (UILabel *)badgeView {
    if (!_badgeView) {
        _badgeView = [[UILabel alloc] init];
        _badgeView.font = GCFont_GilroyMedium(9);
        _badgeView.textColor = UIColor.whiteColor;
        _badgeView.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _badgeView.layer.masksToBounds = YES;
        _badgeView.layer.cornerRadius = 7;
        _badgeView.layer.borderColor = UIColor.whiteColor.CGColor;
        _badgeView.layer.borderWidth = 2.f;
        _badgeView.textAlignment = NSTextAlignmentCenter;
        _badgeView.hidden = YES;
    }
    return _badgeView;
}

- (UIImageView *)headerBgView {
    if (!_headerBgView) {
        _headerBgView = [[UIImageView alloc] initWithImage:[GCMomentModuleService imageNamed:@"moment_header_bg"]];
    }
    return _headerBgView;
}

#pragma mark -认证

- (void)alertAuthentication
{
    
    GCUserModel *user = MWCache.user;
    
    if(user.gender == GCGenderTypeFemale && !user.realAuth && !user.idAuth){
        
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"您还未完成认证" msg:@"完成真人认证和实名认证后才能发布动态哦" leftTitle:@"暂不认证" leftAction:^(MWAlerter *alerter) {
            
        } rightTitle:@"去认证" rightAction:^(MWAlerter *alerter) {
            //[self dismissViewControllerAnimated:YES completion:nil];
            
            UIViewController* vc = [GCMineModuleService getMyAuthViewController];
            [self.navigationController pushViewController:vc animated:YES];
            
        } hideWhenTouchOutside:NO];
       // maker.superView = self.view;
        [MWAlerter alertMaker:maker];
        return;
    }
    [[QX9_GCMomentPublishManager_MY7 shareInstance] startByPickImagesFromVC:self];
    
   
}

@end
