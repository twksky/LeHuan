//
//  GCFamilyViewController.m
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCFamilyViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCFamilyItemViewController_MY7.h"
#import "QX9_GCCreateFamilyViewController_MY7.h"
#import "QX9_GCFamilySearchViewController_MY7.h"

#import "QX9_GCCreateFamilyPermissionModel_MY7.h"
#import "QX9_GCFamilyInfoHeaderView_MY7.h"


#import "QX9_GCChatRoomDetaillViewController_MY7.h"
#import "QX9_GCCreateFamilyAuthViewController_MY7.h"

#import <GCPublic/QX9_GCBannerView_MY7.h>

@interface QX9_GCFamilyViewController_MY7 ()<AFPageClientDelegate>

/// 运营位
@property (nonatomic, strong) QX9_GCBannerView_MY7 * adV;

/// 我的家族信息
@property (nonatomic, strong) QX9_GCFamilyInfoHeaderView_MY7 * myFamilyV;
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
//同城
@property (nonatomic, strong) QX9_GCFamilyItemViewController_MY7 * sameCityByVc;
//附近
@property (nonatomic, strong) QX9_GCFamilyItemViewController_MY7 * nearByVc;

/// 日榜
@property (nonatomic, strong) QX9_GCFamilyItemViewController_MY7 * dayRankByVc;

// 周榜
@property (nonatomic, strong) QX9_GCFamilyItemViewController_MY7 * weekRankVc;

// 全部
@property (nonatomic, strong) QX9_GCFamilyItemViewController_MY7 * allByVC;

@property (nonatomic, strong) UIView *tableVHeaderV;

@end

@implementation QX9_GCFamilyViewController_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(setupData) name:GCNotification_DidOneKeyJoinFamily object:nil];
    
}


- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    [self setupData];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    if (self.pageClient.selectedVc == self.allByVC) {
        [self.allByVC showRandFamilyJoinRedPack];
    }
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (UIView *)tableVHeaderV {
    if (!_tableVHeaderV) {
        _tableVHeaderV = [UIView new];
    }
    return _tableVHeaderV;
}

#pragma mark- Data
- (void)setupData {
    WeakSelf(self);
    
    //获取banner
    [[[[GCApi new]  makeDataClass:[GCBannerListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.adV.model =  response.data;
        }
        [self.adV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            if (!self.adV.model.banners.count) {
                make.height.mas_equalTo(0);
                make.top.offset(0);
            } else {
                make.height.mas_equalTo(GCScaleFloat(61));
                make.top.offset(10);
            }
        }];
        [self requestFamilyData];

    }] getBannerListWithType:GCBannerType_family];
}

- (void)requestFamilyData {
    WeakSelf(self);
    //我的家族数据
    [[[self.api makeDataClass:[GCFamilyDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCFamilyDetailModel * model = response.data;
            
            
            if (model) {
                MWCache.user.family = model.info;
                MWCache.user = MWCache.user;
                //有家族
                self.tableVHeaderV.userInteractionEnabled = YES;
                self.tableVHeaderV.backgroundColor = [UIColor whiteColor];
                
                [self.tableVHeaderV addSubview:self.myFamilyV];
                [self.myFamilyV mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(self.adV.mas_bottom).offset(0);
                    make.left.right.offset(0);
                    make.bottom.offset(-10);
                }];
                [self.myFamilyV setInfoData:model];
                
            } else {
                //无家族
                self.tableVHeaderV.userInteractionEnabled = YES;
                [self.adV mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.offset(16);
                    make.right.offset(-16);
                    if (!self.adV.model.banners.count) {
                        make.height.mas_equalTo(0);
                        make.top.offset(0);
                        make.bottom.offset(0);
                    } else {
                        make.height.mas_equalTo(GCScaleFloat(61));
                        make.top.offset(10);
                        make.bottom.offset(-10);
                    }
                }];
            }
            [self configTableViewHeader];
            [self setupNav];

        } else {
            MWToast.showMsg(response.msg);
        }
        
    }] getMyFamilyInfo];

}

- (void)configTableViewHeader {
    [self.tableVHeaderV layoutIfNeeded];
    CGFloat height = [self.tableVHeaderV systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.tableVHeaderV.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.tableVHeaderV.frame = frame;
    self.pageClient.tableView.tableHeaderView = self.tableVHeaderV;
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    
    [self initNavigationItemWithTitle:@"家族" backgroundColor:nil showLine:NO];

    [self configPageClient];
    
    [self setupNav];
    
}

- (void)setupNav {
    //没家族的才显示创建
    UIView * navRightV = [UIView new];
    
    UIButton * rightBtn = [UIButton new];
    [rightBtn setTitle:@"创建家族" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    [rightBtn addTarget:self action:@selector(createChatRoomAction) forControlEvents:UIControlEventTouchUpInside];
    rightBtn.titleLabel.font = GCFont_Regular(16);
    [rightBtn sizeToFit];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    
    UIButton * searchBtn = [UIButton new];
    [searchBtn setImage:[GCIMModuleService imageNamed:@"im_nav_search"] forState:UIControlStateNormal];
    [searchBtn addTarget:self action:@selector(searchAction) forControlEvents:UIControlEventTouchUpInside];
    
    BOOL hasFamily = (MWCache.user.family.familyId > 0)?YES:NO;
    
    if (!hasFamily) {
        
        [navRightV addSubview:searchBtn];
        [searchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.bottom.offset(0);
            make.width.height.mas_equalTo(NaviBar_H - StatusBar_H);
        }];
        
        [navRightV addSubview:rightBtn];
        [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
            make.left.equalTo(searchBtn.mas_right);
            make.right.offset(0);
        }];
        
        
    } else {
        [navRightV addSubview:searchBtn];
        [searchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.bottom.offset(0);
            make.width.height.mas_equalTo(NaviBar_H - StatusBar_H);
            make.right.offset(0);
        }];
        
    }
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:navRightV];
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return 4;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    
    GCSubFamilyType subType = index+1;
    switch (index) {
        case 0:
            subType = GCSubFamilyTypeAll;
            break;
        default:
            subType = index+1;
            break;
    }
    
    switch (subType) {
//        case GCSubFamilyTypeSameCity: {
//            if (!self.sameCityByVc) {
//                self.sameCityByVc = [[GCFamilyItemViewController alloc] initWithType:GCSubFamilyTypeSameCity];
//            }
//            [self.sameCityByVc loadData];
//            item.childViewController = self.sameCityByVc;
//            item.content = @"同城";
//        }
//            break;
        case GCSubFamilyTypeNearby: {
            if (!self.nearByVc) {
                self.nearByVc = [[QX9_GCFamilyItemViewController_MY7 alloc] initWithType:GCSubFamilyTypeNearby];
            }
//            [self.nearByVc loadData];
            item.childViewController = self.nearByVc;
            item.content = @"附近";
        }
            break;
        case GCSubFamilyTypeDayRank: {
            if (!self.dayRankByVc) {
                self.dayRankByVc = [[QX9_GCFamilyItemViewController_MY7 alloc] initWithType:GCSubFamilyTypeDayRank];
            }
            item.childViewController = self.dayRankByVc;
            item.content = @"日榜";
        }
            break;
        case GCSubFamilyTypeWeekRank: {
            if (!self.weekRankVc) {
                self.weekRankVc = [[QX9_GCFamilyItemViewController_MY7 alloc] initWithType:GCSubFamilyTypeWeekRank];
            }
            item.childViewController = self.weekRankVc;
            item.content = @"周榜";
        }
            break;
        case GCSubFamilyTypeAll: {
            if (!self.allByVC) {
                self.allByVC = [[QX9_GCFamilyItemViewController_MY7 alloc] initWithType:GCSubFamilyTypeAll];
            }
            item.childViewController = self.allByVC;
            item.content = @"全部";
        }
            break;
        default:
            break;
    }
    
    if (item.childViewController) {
        QX9_GCFamilyItemViewController_MY7 * vc =  (QX9_GCFamilyItemViewController_MY7 *)item.childViewController;
        WeakSelf(self);
        [vc setJoinFamilySuccess:^{
           //加入家族成功
            [weakself setupData];
            MWToast.showMsg(@"加入家族成功");
        }];
    }
    
    return item;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    
    if ([pageClient.selectedVc respondsToSelector:@selector(loadData)]) {
        [pageClient.selectedVc loadData];
    }
    if (pageClient.selectedVc == self.allByVC) {
        [self.allByVC showRandFamilyJoinRedPack];
    }
}

//- (AFPageItemBadge *)pageClient:(AFPageClient *)pageClient badgeForItemAtIndex:(NSInteger)index {
//
//    AFPageItemBadge *badgeItem = [AFPageItemBadge new];
//    badgeItem.backgroundColor = [UIColor colorWithHexString:@"FF56A7"];
//    badgeItem.content = AFPageItemBadgeRedDot;
//    badgeItem.offset = CGPointMake(-2, 10);
//    return badgeItem;
//}

- (UIView *)headerViewForPageClient:(AFPageClient *)pageClient {
    
    return nil;
}

#pragma mark- Event

/// 创建聊天室
- (void)createChatRoomAction {
    
    
    WeakSelf(self);
    //权限判断
    [[[self.api makeDataClass:[QX9_GCCreateFamilyPermissionModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            QX9_GCCreateFamilyPermissionModel_MY7 * model = response.data;
            
            //判断权限
            //真人 实人 认证
            if (MWCache.user.idAuth && MWCache.user.realAuth) {
                
                //@"当前土豪等级、魅力等级需要超过N级才可以创建聊天室" 男 土豪，女 魅力
                BOOL isMan = (MWCache.user.gender == GCGenderTypeMale)?YES:NO;
//                NSString * msg =  [NSString stringWithFormat:@"当前%@需要超过%d级才可以创建家族", isMan?@"土豪等级":@"魅力等级",isMan?model.wealth.level:model.charm.level];
                NSString * msg =  [NSString stringWithFormat:@"当前土豪等级、魅力等级需要超过%d级才可以创建家族",isMan?model.wealth.level:model.charm.level];
                BOOL enablePermission = isMan?(MWCache.user.wealth.level >= model.wealth.level):(MWCache.user.charm.level >= model.charm.level);
                if (enablePermission) {
                    
                    QX9_GCCreateFamilyViewController_MY7 * vc = [[QX9_GCCreateFamilyViewController_MY7 alloc] init];
                    [weakself.navigationController pushViewController:vc animated:YES];
                    
                    [vc setCompleteBlk:^(int64_t familyId) {
                        
                        [weakself setupData];
                        
                        //跳转到家族详情页
                        UIViewController * vc = [GCIMModuleService getFamilyDetailViewControllerWithFamilyId:familyId];
                        [weakself.navigationController pushViewController:vc animated:YES];
                        
                    }];
                    
                } else {
                    
                    [MWAlerter alertTitle:@"提示" msg:msg leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                        
                    } hideWhenTouchOutside:YES];
                }
            } else {
                //去认证界面
                QX9_GCCreateFamilyAuthViewController_MY7 * vc = [[QX9_GCCreateFamilyAuthViewController_MY7 alloc] init];
                vc.createAuthType = GCCreateAuthTypeFamily;
                [weakself.navigationController pushViewController:vc animated:YES];
                
            }
        } else {
            MWToast.showMsg(response.msg);
        }
        
    }] checkCreateFamilyPermission];
}

/// 搜索家族
- (void)searchAction {
    
    
    QX9_GCFamilySearchViewController_MY7 * vc = [[QX9_GCFamilySearchViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
    
    
}

#pragma mark- Getting
///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.style = AFPageClientStylePullItem;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.whiteColor;
    configuration.insets = UIEdgeInsetsMake(0, 10, 0, 90);
    configuration.itemSpace = 20;
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, Screen_H - NaviBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    UITableView *tableView = [self.pageClient performSelector:@selector(tableView)];
    tableView.scrollEnabled = NO;
    tableView.allowsSelection = NO;
    [self.pageClient reloadData];
    
}

- (QX9_GCBannerView_MY7 *)adV {
    if (!_adV) {
        _adV = [QX9_GCBannerView_MY7 new];
        _adV.frame = CGRectMake(0, 0, Screen_W, 56);
        
        _adV.layer.cornerRadius = 15;
        _adV.clipsToBounds = YES;
        [self.tableVHeaderV addSubview:self.adV];
    }
    return _adV;
    
}

- (QX9_GCFamilyInfoHeaderView_MY7 *)myFamilyV {
    if (!_myFamilyV) {
        _myFamilyV = [[QX9_GCFamilyInfoHeaderView_MY7 alloc] init];
        
        WeakSelf(self);
        
        [_myFamilyV setGoDetailBlk:^(int64_t familyId) {
            //去详情
            StrongSelf(self);
            
            
            QX9_GCChatRoomDetaillViewController_MY7 * vc = [[QX9_GCChatRoomDetaillViewController_MY7 alloc] initWithChatRoomId:familyId];
            [self.navigationController pushViewController:vc animated:YES];
        }];
        
        [_myFamilyV setItemClickBlk:^(GCFamilyMemberModel * _Nonnull mem) {
            //点击跳转到用户详情
            StrongSelf(self);
            UIViewController *userVc = [GCMineModuleService getUserInfoViewController:mem.info.userId withFromType:GCUserDetailFromTypeFamilyList];
            [self.navigationController pushViewController:userVc animated:YES];
        }];
        
        
    }
    return _myFamilyV;
}

@end

