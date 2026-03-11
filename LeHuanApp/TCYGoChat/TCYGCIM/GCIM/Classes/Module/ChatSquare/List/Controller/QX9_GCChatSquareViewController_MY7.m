//
//  GCChatSquareViewController.m
//  GCIM
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCChatSquareViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCSubChatSquareViewController_MY7.h"
#import "QX9_GCCreateChatRoomViewController_MY7.h"

#import "QX9_GCCreateFamilyPermissionModel_MY7.h"
#import "QX9_GCCreateFamilyAuthViewController_MY7.h"
#import "GCFamilyDetailModel.h"

@interface QX9_GCChatSquareViewController_MY7 ()<AFPageClientDelegate>
    
/// 头部推荐房间
@property (nonatomic, strong) UIView * headerV;
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;

/// 同城
@property (nonatomic, strong) QX9_GCSubChatSquareViewController_MY7 * sameCityVc;
/// 最近访问
@property (nonatomic, strong) QX9_GCSubChatSquareViewController_MY7 * rencentVisitVc;

/// 关注
@property (nonatomic, strong) QX9_GCSubChatSquareViewController_MY7 * focusOnVc;

@end

@implementation QX9_GCChatSquareViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    [self setupData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark- Data
- (void)setupData {
    //我的家族数据
    WeakSelf(self);
    [[[self.api makeDataClass:[GCFamilyDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        [weakself setupNav];
    }] getMyFamilyInfo];
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    
    [self initNavigationItemWithTitle:@"聊天广场" backgroundColor:nil showLine:NO];

    [self setupNav];
    [self configPageClient];

}
- (void)setupNav {
    BOOL hasFamily = (MWCache.user.family.familyId > 0)?YES:NO;
    
    //没家族的才显示创建
    if (!hasFamily) {
        UIButton * rightBtn = [UIButton new];
        [rightBtn setTitle:@"创建聊天室" forState:UIControlStateNormal];
        [rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        [rightBtn addTarget:self action:@selector(createChatRoomAction) forControlEvents:UIControlEventTouchUpInside];
        rightBtn.titleLabel.font = GCFont_Regular(16);
        [rightBtn sizeToFit];
        self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    } else {
        self.navigationItem.rightBarButtonItem  = nil;
    }
}
#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return 3;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    
    switch (index) {
        case 0: {
            if (!self.sameCityVc) {
                self.sameCityVc = [[QX9_GCSubChatSquareViewController_MY7 alloc] initWithType:GCSubChatSquareTypeSameCity];
            }
            [self.sameCityVc loadData];
            item.childViewController =  self.sameCityVc;
            item.content = @"全部";
        }
            break;
        case 1: {
            if (!self.rencentVisitVc) {
                self.rencentVisitVc =  [[QX9_GCSubChatSquareViewController_MY7 alloc] initWithType:GCSubChatSquareTypeRecent];
            }
            item.childViewController = self.rencentVisitVc;
            item.content = @"最近访问";
        }
            break;
        case 2: {
            if (!self.focusOnVc) {
                self.focusOnVc = [[QX9_GCSubChatSquareViewController_MY7 alloc] initWithType:GCSubChatSquareTypeFocusOn];;
            }
            item.childViewController = self.focusOnVc;
            item.content = @"关注";
        }
            break;
           
        default: {
           
        }
            break;
    }
    return item;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    switch (index) {
        case 0:
        {
            [self.sameCityVc loadData];
        }
            break;
        case 1:
        {
            [self.rencentVisitVc loadData];
        }
            break;
        case 2:
        {
            [self.focusOnVc loadData];
        }
            break;
            
        default:
            break;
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
    return self.headerV;
}

#pragma mark- Event

/// 创建聊天室
- (void)createChatRoomAction {
    
    WeakSelf(self);
    //权限判断
    [[[self.api makeDataClass:[QX9_GCCreateFamilyPermissionModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            QX9_GCCreateFamilyPermissionModel_MY7 * model = response.data;
           
            
            //真人 实人 认证
            if (MWCache.user.idAuth && MWCache.user.realAuth) {
                
                //判断权限
                //@"当前土豪等级、魅力等级需要超过N级才可以创建聊天室" 男 土豪，女 魅力
                BOOL isMan = (MWCache.user.gender == GCGenderTypeMale)?YES:NO;
//                NSString * msg =  [NSString stringWithFormat:@"当前%@需要超过%d级才可以创建聊天室", isMan?@"土豪等级":@"魅力等级",isMan?model.wealth.level:model.charm.level];
                NSString * msg =  [NSString stringWithFormat:@"当前土豪等级、魅力等级需要超过%d级才可以创建聊天室",isMan?model.wealth.level:model.charm.level];
                
                BOOL enablePermission = isMan?(MWCache.user.wealth.level >= model.wealth.level):(MWCache.user.charm.level >= model.charm.level);
                if (enablePermission) {
                    
                    QX9_GCCreateChatRoomViewController_MY7 * vc = [[QX9_GCCreateChatRoomViewController_MY7 alloc] init];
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
                vc.createAuthType = GCCreateAuthTypeChat;
                [weakself.navigationController pushViewController:vc animated:YES];
            }
            
            
        } else {
            MWToast.showMsg(response.msg);
        }
        
    }] checkCreateFamilyPermission];
}

#pragma mark- Getting
///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
//    configuration.style = AFPageClientStylePullItem;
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
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UICollectionView *collectionView = [self.pageClient performSelector:@selector(collectionView)];
        collectionView.allowsSelection = NO;;
    });

}

- (UIView *)headerV {
    if (!_headerV) {
        _headerV = [[UIView alloc] init];
        _headerV.backgroundColor = [UIColor yellowColor];
        //有头部的
//        _headerV.frame = CGRectMake(0, 0, Screen_W, 100);
        _headerV.frame = CGRectMake(0, 0, Screen_W, 0);
    }
    return _headerV;
}

@end
