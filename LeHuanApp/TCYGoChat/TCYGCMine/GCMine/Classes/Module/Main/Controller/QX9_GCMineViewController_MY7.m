//
//  GCMineViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCMineViewController_MY7.h"
#import "QX9_GCMineHeaderView_MY7.h"
#import <Masonry/Masonry.h>

#import "QX9_GCMineItemCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCUserInfoViewController_MY7.h"

#import <GCPublic/GCIMModuleService.h>

#import "QX9_GCIncomeViewController_MY7.h"
#import "QX9_GCRechargeViewController_MY7.h"

#import "QX9_GCShareViewController_MY7.h"
#import "QX9_GCTaskViewController_MY7.h"
#import "QX9_GCAuthViewController_MY7.h"
#import "QX9_GCRingViewController_MY7.h"

#import "QX9_GCHistoryViewController_MY7.h"
#import "QX9_GCSettingViewController_MY7.h"
#import "TCYGCBannerListModel.h"
#import "QX9_GCOtherUserInfoViewController_MY7.h"

#import <GCPublic/GCDataSource.h>
#import "QX9_GCMyPageModel_MY7.h"
#import "QX9_GCSignInTaskListModel_MY7.h"
#import "QX9_GCEditInfoViewController_MY7.h"

#import "QX9_GCOpenVIPViewController_MY7.h"
#import "MWAlerter+Mine.h"

#import <GCPublic/GCUnreadService.h>
#import "QX9_GCTaskListModel_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <GCPublic/QX9_GCBannerView_MY7.h>
#import "QX9_GCKnapsackViewController_MY7.h"
#import "QX9_GCRoamSettingViewController_MY7.h"
#import "QX9_GCVideoShowUploadViewController_MY7.h"


typedef enum : NSUInteger {
    GCMineCellTypeShare, ///<分享
    GCMineCellTypeTask, //任务
    GCMineCellTypeAuth, //认证
    GCMineCellTypeNoble, //贵族
    GCMineCellTypeRing, //戒指
    GCMineCellTypeCar, //座驾
    GCMineCellTypeVisit, //看过我
    GCMineCellTypeCustomerService, ///< 在线客服
    GCMineCellTypeHelp,  ///< 帮助反馈
    GCMineCellTypeReport, ///< 举报中心
    GCMineCellTypeSetting, ///< 设置
    GCMineCellTypeLocationRoam, ///< 位置漫游
    

} GCMineCellType;

@interface QX9_GCMineViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表头部
@property (nonatomic, strong) QX9_GCMineHeaderView_MY7          *headerV;
/// 列表
@property (nonatomic, strong) UITableView               *tableView;
/// 数据源
@property (nonatomic, strong) NSMutableArray<NSArray *> *dataArr;
/// 任务cell 用于开启停止 滚动视图
@property (nonatomic, strong) QX9_GCMineItemCell_MY7            *taskCell;
/// 看过我cell
@property (nonatomic, strong) QX9_GCMineItemCell_MY7            *visitMeCell;
/// banner
@property (nonatomic, strong) QX9_GCBannerView_MY7 *bannerView;

@end

@implementation QX9_GCMineViewController_MY7

#pragma mark - 生命周期

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setupUI];
    [self getBannerData];
    
    // 签到弹窗
    [GCMineModuleService showSignInAlertIsAuto:YES isShowHud:NO successBlk:nil];
    
    [self addNotification];
    
#if DEBUG
    [self showTestView];
#endif
}



- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self setupCellData];
    [_taskCell reloadDataAndStartRoll];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [_taskCell stopScrView];
}


#pragma mark - Notification

- (void)addNotification
{
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(purchaseVipSuccess:) name:GCNotification_IPAPurchaseVipSuccess object:nil];
}

- (void)purchaseVipSuccess:(NSNotification *)note
{
    [self.headerV setUserInfo:MWCache.user];
}

#pragma mark- UI
/// UI相关
- (void)setupUI {
    
    [self.view addSubview:self.tableView];
    
    UIView *backgroundView = [[UIView alloc]init];
    backgroundView.backgroundColor = GCColor_Background;
    //渐变背景
    UIImageView * headerColorBg = [[UIImageView alloc]initWithFrame:CGRectMake(0, 0, Screen_W, GCScaleFloat(162))];
    headerColorBg.userInteractionEnabled = YES;
    headerColorBg.contentMode = UIViewContentModeScaleAspectFill;
    headerColorBg.image = [GCMineModuleService imageNamed:@"mine_header_bg"];
    [backgroundView addSubview:headerColorBg];
    _tableView.backgroundView = backgroundView;
    
    _tableView.backgroundColor = UIColor.clearColor;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - TabBar_H);
    }];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    
    [self.headerV setUserInfo:MWCache.user];
    _tableView.tableHeaderView = self.headerV;
    
    _tableView.tableFooterView = ({
        UIView * tmp = [UIView new];
        tmp.backgroundColor = [UIColor clearColor];
        tmp.frame = CGRectMake(0, 0, Screen_W, 30);
        tmp;
    });
    
}
#pragma mark- Data
/// 初始化cell展示
- (void)setupCellData {
    
    //GCUserModel *user = MWCache.user;
    
    //每日任务
    NSMutableArray * section1Arr = [[NSMutableArray alloc] init];
    NSDictionary *itemTask = @{@"icon":[GCMineModuleService imageNamed:@"mine_task"],@"title":@"每日任务",@"tag": @(GCMineCellTypeTask)};
    [section1Arr addObject:itemTask];
    
    // 我的背包
//    NSDictionary *itemBag = @{@"icon":[GCMineModuleService imageNamed:@"mine_task"],@"title":@"我的背包",@"tag": @(GCMineCellTypeKnapsack)};
//    [section1Arr addObject:itemBag];
    
    //我的认证
    
    NSDictionary *itemAuth = @{@"icon":[GCMineModuleService imageNamed:@"mine_auth"],@"title":@"我的认证",@"tag": @(GCMineCellTypeAuth)};
    [section1Arr addObject:itemAuth];
    
    // 位置漫游
    NSDictionary *itemRoam = @{@"icon":[GCMineModuleService imageNamed:@"mine_location"],@"title":@"位置隐藏",@"tag": @(GCMineCellTypeLocationRoam)};
    [section1Arr addObject:itemRoam];
    
    // 谁看过我
//    NSDictionary *itemVisit = @{@"icon":[GCMineModuleService imageNamed:@"mine_visitMe"],@"title":@"谁看过我",@"tag": @(GCMineCellTypeVisit)};
//    [section1Arr addObject:itemVisit];
    
    

    
//    NSMutableArray * section1Arr = @[
//        @{@"icon":[GCMineModuleService imageNamed:@"mine_task"],@"title":@"每日任务",@"tag": @(GCMineCellTypeTask)},
//        @{@"icon":[GCMineModuleService imageNamed:@"mine_auth"],@"title":@"我的认证",@"tag": @(GCMineCellTypeAuth)},
////        @{@"icon":[GCMineModuleService imageNamed:@"mine_noble"],@"title":@"贵族",@"tag": @(GCMineCellTypeNoble)},
//        //        @{@"icon":[GCMineModuleService imageNamed:@"mine_task"],@"title":@"戒指",@"tag": @(GCMineCellTypeRing)},
////        @{@"icon":[GCMineModuleService imageNamed:@"mine_car"],@"title":@"座驾",@"tag": @(GCMineCellTypeCar)},
//        @{@"icon":[GCMineModuleService imageNamed:@"mine_visitMe"],@"title":@"谁看过我",@"tag": @(GCMineCellTypeVisit)}].mutableCopy;
////    if (!GoChat.isAppReviewing) {
////        [section1Arr insertObject:@{@"icon":[GCMineModuleService imageNamed:@"mine_shareCash"],@"title":@"分享领现金",@"tag": @(GCMineCellTypeShare)} atIndex:0];
////    }
    
    NSMutableArray *section2Arr = @[
        @{@"icon":[GCMineModuleService imageNamed:@"mine_customerService"],@"title":@"在线客服",@"tag": @(GCMineCellTypeCustomerService)},
        @{@"icon":[GCMineModuleService imageNamed:@"mine_help"],@"title":@"帮助与反馈",@"tag": @(GCMineCellTypeHelp)},
        @{@"icon":[GCMineModuleService imageNamed:@"mine_report"],@"title":@"举报中心",@"tag": @(GCMineCellTypeReport)},
        @{@"icon":[GCMineModuleService imageNamed:@"mine_setting"],@"title":@"设置",@"tag": @(GCMineCellTypeSetting)},
    ].mutableCopy;
    
    self.dataArr = [NSMutableArray arrayWithArray:@[section1Arr,section2Arr]];
    [self.tableView reloadData];
    WeakSelf(self);
    
    //获取 好友数等
    [[[self.api makeDataClass:[QX9_GCMyPageModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCMyPageModel_MY7 * model = response.data;
            [self.headerV setOtherInfo:model];
            [self.visitMeCell setUpNum:model.beVisited];
            if (model.beVisited > 0) {
                //红点
                [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:GCBadgeTypeRedDot num:model.beVisited];
            }
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getMyPage];
    

    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            [weakself.headerV setUserInfo:MWCache.user];
            weakself.tableView.tableHeaderView = weakself.headerV;
        }
        
    }]getUserInfoDetailWithUserId:MWCache.user.userId access:NO];
    
    if (!MWCache.taskList.count) {
        [[[self.api makeDataClass:[QX9_GCTaskListModel_MY7 class] ] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            if (response.isSuccess) {
                QX9_GCTaskListModel_MY7 * model = response.data;
                NSMutableArray * userTaskList = [NSMutableArray array];
                if (model.newbie.count) {
//                    //新手任务隐藏已完成的-- 改成轮播不隐藏
//                    NSPredicate * pre = [NSPredicate predicateWithFormat:@"finished=NO"];
//                    NSArray * undoNewbieTask = [model.newbie filteredArrayUsingPredicate:pre];
                    [userTaskList addObjectsFromArray:model.newbie];
                }
                if (model.daily.count) {
                    [userTaskList addObjectsFromArray:model.daily];
                }
                MWCache.taskList = userTaskList;
                [self.tableView reloadData];
            }
        }] getTaskList];
    }
    
    ///有签到列表缓存数据则直接使用缓存
    if (MWCache.signInTaskList) {
        [weakself.headerV setSignInfo:MWCache.signInTaskList];
    }else{
        ///获取签到数据
        [self requestSignInInfoData];
    }
}

/// 请求签到数据
- (void)requestSignInInfoData{
    WeakSelf(self);
    [[[[GCApi new] makeDataClass:[QX9_GCSignInTaskListModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCSignInTaskListModel_MY7 * model = response.data;
            MWCache.signInTaskList = model;
            //GCLog(@"MWCache.signInTaskList :%@",MWCache.signInTaskList);
            
            [weakself.headerV setSignInfo:model];
        }else{
            [weakself.headerV setSignInfo:MWCache.signInTaskList];
        }
    }] getSignInList];
}

/// 获取banner
- (void)getBannerData {
    WeakSelf(self);
    [[[self.api  makeDataClass:[GCBannerListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
//            [self.headerV setBannerInfo:response.data];
            self.bannerView.model = response.data;
            [self.tableView reloadData];
        } else {
//            [self.headerV setBannerInfo:nil];
        }
        [self.tableView reloadData];
    }] getBannerListWithType:GCBannerType_mine];
}

/// 我的红点
+ (void)getMineTabPoint {
    [[[[GCApi new] makeDataClass:[QX9_GCMyPageModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCMyPageModel_MY7 * model = response.data;
            //红点
            [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:model.beVisited ? GCBadgeTypeRedDot : GCBadgeTypeNone num:model.beVisited];
            
        }
    }] getMyPage];
}


#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return  self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCMineItemCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCMineItemCell"];
    if (cell == nil) {
        cell = [[QX9_GCMineItemCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"GCMineItemCell"];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
    }
    
    NSDictionary * dic = self.dataArr[indexPath.section][indexPath.row];
    GCMineCellType currType = [dic[@"tag"] intValue];
    
    if (currType == GCMineCellTypeTask) {
        //任务
        NSArray * taskNameList = [MWCache.taskList valueForKeyPath:@"name"];
        if (!self.taskCell) {
            
            [cell setIconImg:dic[@"icon"] title:dic[@"title"] scrArr:taskNameList];
            self.taskCell = cell;
        } else {
            cell =  self.taskCell;
            [cell setIconImg:dic[@"icon"] title:dic[@"title"] scrArr:taskNameList];
        }
    } else if (currType == GCMineCellTypeVisit) {
        //看过我
        [cell setIconImg:dic[@"icon"] title:dic[@"title"] num:0];
        self.visitMeCell = cell;
    } else {
        [cell setIconImg:dic[@"icon"] title:dic[@"title"]];
    }
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (self.dataArr[indexPath.section].count == 1) {
            [cell isTopAndBottom];
        }
        else if (indexPath.row == 0) {
            [cell isTop];
        }
        else if(self.dataArr[indexPath.section].count == (indexPath.row + 1)) {
            [cell isBottom];
        }
        else{
            [cell isCenter];
        }
    });
    return cell;
    
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {

    NSDictionary * dic = self.dataArr[indexPath.section][indexPath.row];
    GCMineCellType currType = [dic[@"tag"] intValue];
    [self cellClickAction:currType];
}

//隐藏多余的cell分割线
- (void)setExtraCellLineHidden: (UITableView *)tableView{
  
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    
    if (section == 0 && self.bannerView.model.banners.count>0) {
        UIView *view = [UIView new];
        [self.bannerView removeFromSuperview];
        [view addSubview:self.bannerView];
        [self.bannerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            make.top.offset(10);
            make.height.mas_equalTo(GCScaleFloat(kAppBannerHeight));
           // make.bottom.mas_equalTo(0);
        }];
        return view;
    }
    
    return [UIView new];
}
- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
//    if (section == 0 && self.bannerView.model.banners.count>0) {
//        UIView *view = [UIView new];
//        [self.bannerView removeFromSuperview];
//        [view addSubview:self.bannerView];
//        [self.bannerView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.offset(16);
//            make.right.offset(-16);
//            make.top.offset(10);
//            make.height.mas_equalTo(GCScaleFloat(61));
//            make.bottom.mas_equalTo(0);
//        }];
//        return view;
//    }
    return [UIView new];
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section == 0 && self.bannerView.model.banners.count>0) {
        return GCScaleFloat(kAppBannerHeight)+10+10;
    }
    return 10;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
//    if (section == 0 && self.bannerView.model.banners.count>0) {
//        return 71;
//    }
    return CGFLOAT_MIN;
}

- (QX9_GCBannerView_MY7 *)bannerView {
    if (!_bannerView) {
        _bannerView = [[QX9_GCBannerView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W-32, GCScaleFloat(kAppBannerHeight))];
        _bannerView.layer.masksToBounds = YES;
        _bannerView.layer.cornerRadius = 8.f;
    }
    return _bannerView;
}


#pragma mark- Event
/// tableView头部触发的响应回调
- (void)setHeaderAction {
    
    __weak typeof(self) weakSelf = self;
    [_headerV setItemModuleClickBlk:^(GCMineHeaderType type) {
        
        switch (type) {
            case GCMineHeaderTypeUserInfo: //用户信息
            {

                
                QX9_GCUserInfoViewController_MY7 * vc = [[QX9_GCUserInfoViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
                              
            }
                break;
            case GCMineHeaderTypeFriend: //好友
            {
//                UIViewController * vc = [GCIMModuleService getFriendViewControllerInIndex:1];
//                [weakSelf.navigationController pushViewController:vc animated:YES];
                [weakSelf goIMTabWithHeaderType:GCMineHeaderTypeFriend];
            }
                break;
            case GCMineHeaderTypeFollow: //关注
            {
//                UIViewController * vc = [GCIMModuleService getFriendViewControllerInIndex:2];
//                [weakSelf.navigationController pushViewController:vc animated:YES];
                [weakSelf goIMTabWithHeaderType:GCMineHeaderTypeFollow];
            }
                break;
            case GCMineHeaderTypeFans: //粉丝
            {
//                UIViewController * vc = [GCIMModuleService getFriendViewControllerInIndex:3];
//                [weakSelf.navigationController pushViewController:vc animated:YES];
                [weakSelf goIMTabWithHeaderType:GCMineHeaderTypeFans];
            }
                break;
            case GCMineHeaderTypeKnapsack: //背包
            {
                QX9_GCKnapsackViewController_MY7 * vc = [[QX9_GCKnapsackViewController_MY7 alloc] initWithIndex:0];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCMineHeaderTypeFamily: //家族
            {
                UIViewController * vc = [GCIMModuleService getFamilyController];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
                
            case GCMineHeaderTypeIncome: //收益
            {
                QX9_GCIncomeViewController_MY7 * vc = [[QX9_GCIncomeViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
                
            case GCMineHeaderTypeRecharge: //充值
            {
                QX9_GCRechargeViewController_MY7 * vc = [[QX9_GCRechargeViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCMineHeaderTypeNoble: //贵族
            {
                QX9_GCOpenVIPViewController_MY7 * vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCMineHeaderTypeShare: //分享
            {
                UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
                shareVc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:shareVc animated:YES];
            }
                break;
            case GCMineHeaderTypeEdit: //编辑资料
            {
//                GCEditInfoViewController * vc = [[GCEditInfoViewController alloc] init];
//                vc.hidesBottomBarWhenPushed = YES;
//                [weakSelf.navigationController pushViewController:vc animated:YES];
                
                QX9_GCUserInfoViewController_MY7 * vc = [[QX9_GCUserInfoViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
                
            case GCMineHeaderTypeOpenNoble: //开通贵族
            {
                QX9_GCOpenVIPViewController_MY7 * vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
            }
                break;
            case GCMineHeaderTypeSignIn: //签到
            {
                [weakSelf signInAction];
            }
                break;
            case GCMineHeaderTypeVisitMe: //谁看过我
            {
                QX9_GCHistoryViewController_MY7 * vc = [[QX9_GCHistoryViewController_MY7 alloc] init];
                vc.hidesBottomBarWhenPushed = YES;
                [weakSelf.navigationController pushViewController:vc animated:YES];
                //移除红点
               // [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:GCBadgeTypeNone num:0];
                
            }
                break;
            default:
                break;
        }
        
    }];
}

- (void)signInAction {
    
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];
    [dateFormatter setDateFormat:@"yyyy-MM-dd"];
    NSString *lastDateString = [dateFormatter stringFromDate:[NSDate dateWithTimeIntervalSince1970:ServerTimestamp/1000]];
    
//    if ([lastDateString isEqualToString:MWCache.lastSignInTime]) {
//        MWToast.showMsg(@"该台设备今日已签到过了哦");
//        MWCache.signAlerterClosed = YES;
//        return;
//    }
    
    WeakSelf(self);
    //签到
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            ///更新签到列表数据
            [weakself requestSignInInfoData];
            MWToast.showMsg(@"签到成功");
            
            MWCache.lastSignInTime = lastDateString;
            QX9_GCSignInTaskListModel_MY7 *model = MWCache.signInTaskList;
            __block GCSignInTaskItem *item = nil;
            NSInteger signDays = model.signDays;
            //今天是签到任务的第几天（不管有没有签到）
            NSInteger today = model.today?signDays:signDays+1;
            [model.rewards enumerateObjectsUsingBlock:^(GCSignInTaskItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                if (obj.day == today) {
                    item = obj;
                    *stop = YES;
                }
            }];
            
            if (!GoChat.isAppReviewing) {
                //签到奖励翻倍
                [MWAlerter alertSignInShareWithRewardStr:[NSString stringWithFormat:@"%d%@",item.num/100,item.name?:@""] rewardPic:item.pic rewardTitle: [NSString stringWithFormat:@"恭喜获得%@X%d",item.name?:@"",item.num/100] shareAction:^{
                    //分享给好友
                    UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
                    [GoChat.currentVc.navigationController pushViewController:shareVc animated:YES];
                    
                }];
            }
        }
    }] taskSignIn];
}

/// cell 点击
/// @param type 类型
- (void)cellClickAction:(GCMineCellType)type {
    
    switch (type) {
//        case GCMineCellTypeShare: //分享
//        {
//            UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
//            shareVc.hidesBottomBarWhenPushed = YES;
//            [self.navigationController pushViewController:shareVc animated:YES];
//        }
//            break;
        case GCMineCellTypeTask: //任务
        {
            QX9_GCTaskViewController_MY7 * vc = [[QX9_GCTaskViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCMineCellTypeAuth: //认证
        {
            QX9_GCAuthViewController_MY7 * vc = [[QX9_GCAuthViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCMineCellTypeLocationRoam: //位置漫游
        {
            QX9_GCRoamSettingViewController_MY7 * vc = [[QX9_GCRoamSettingViewController_MY7 alloc] init];
           // QX9_GCVideoShowUploadViewController_MY7 * vc = [[QX9_GCVideoShowUploadViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCMineCellTypeRing: //戒指
        {
            QX9_GCRingViewController_MY7 * vc = [[QX9_GCRingViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;

        case GCMineCellTypeVisit: //看过我
        {
            QX9_GCHistoryViewController_MY7 * vc = [[QX9_GCHistoryViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
            //移除红点
            [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:GCBadgeTypeNone num:0];
            
        }
            break;
        case GCMineCellTypeHelp: //帮助反馈
        {            
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getHelpUrlWithType:GCMineHelpTypeHome questionId:0]];
            [self.navigationController pushViewController:vc animated:YES];
            
        }
            break;
        case GCMineCellTypeSetting: //设置
        {
            QX9_GCSettingViewController_MY7 * vc = [[QX9_GCSettingViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
            
        }
            break;
            
            // 举报中心
        case GCMineCellTypeReport: {
            [self.navigationController pushViewController:GCReportModuleService.getReportCenterViewController animated:YES];
        }
            break;
            
            // 在线客服
        case GCMineCellTypeCustomerService: {
            [GCMineModuleService pushCustomerServiceViewController];
        }
            break;
            
            
        default:
            break;
    }
    
}

// 切换到im 好友列表指定项目
- (void)goIMTabWithHeaderType:(GCMineHeaderType)headerType {
    
    
    switch (headerType) {
        case GCMineHeaderTypeFriend:
        {
            [GCIMModuleService selectTabFriendIndex:1];
        }
            break;
        case GCMineHeaderTypeFollow:
        {
            [GCIMModuleService selectTabFriendIndex:2];
        }
            break;
        case GCMineHeaderTypeFans:
        {
            [GCIMModuleService selectTabFriendIndex:3];
        }
            break;
            
        default:
            break;
    }
}

#pragma mark- Getting
- (QX9_GCMineHeaderView_MY7 *)headerV {
    if (!_headerV) {
        _headerV = [[QX9_GCMineHeaderView_MY7 alloc] init];
        [self setHeaderAction];
    }
    return _headerV;
}

- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.showsVerticalScrollIndicator = NO;
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        }else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
    }
    return _tableView;
}
- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}



- (void)showTestView
{
   
}



@end


