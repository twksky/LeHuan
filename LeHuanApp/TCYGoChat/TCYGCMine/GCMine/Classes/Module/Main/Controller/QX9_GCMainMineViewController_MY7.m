//
//  QX9_GCMainMineViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMainMineViewController_MY7.h"
#import "QX9_GCMineHomeHeader.h"
#import "QX9_GCMineCellStyleItem_MY7.h"
#import "QX9_GCMineOperationItem_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCApi+Mine.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCUserInfoViewController_MY7.h"
#import "QX9_GCKnapsackViewController_MY7.h"
#import "QX9_GCRechargeViewController_MY7.h"
#import "QX9_GCIncomeViewController_MY7.h"
#import "QX9_GCSettingViewController_MY7.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "QX9_GCTaskViewController_MY7.h"
#import "QX9_GCAuthViewController_MY7.h"
#import "QX9_GCRoamSettingViewController_MY7.h"
#import "QX9_GCOpenVIPViewController_MY7.h"
#import "QX9_GCHistoryViewController_MY7.h"
#import "QX9_GCMyPageModel_MY7.h"
#import "TCYGCBannerListModel.h"


@interface QX9_GCMainMineViewController_MY7 ()
@property (nonatomic,strong)NSArray<QX9_GCMineCellStyleItem_MY7*> *styleList;
@property (nonatomic,strong)QX9_GCMyPageModel_MY7 *pageInfo;
@property (nonatomic,strong)GCBannerListModel *bannerList;

@end

@implementation QX9_GCMainMineViewController_MY7

#pragma mark - getter

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hidesNavigationBar = YES;
    [self setUI];
    [self requestData];
}

- (void)setUI
{
    self.tableView.backgroundColor = [UIColor whiteColor];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - TabBar_H);
    }];
    self.tableView.scrollsToTop = NO;
    [self.tableView registerClass:QX9_GCMineUserInfoCell_MY7.class forCellReuseIdentifier:QX9_GCMineUserInfoCell_MY7.viewIdentifier];
    [self.tableView registerClass:QX9_GCMineNumberInfoCell_MY7.class forCellReuseIdentifier:QX9_GCMineNumberInfoCell_MY7.viewIdentifier];
    
    [self.tableView registerClass:QX9_GCMineVipCell_MY7.class forCellReuseIdentifier:QX9_GCMineVipCell_MY7.viewIdentifier];
    [self.tableView registerClass:QX9_GCMineRechargeShareCell_MY7.class forCellReuseIdentifier:QX9_GCMineRechargeShareCell_MY7.viewIdentifier];
    
    [self.tableView registerClass:QX9_GCMineFirstOpCell_MY7.class forCellReuseIdentifier:QX9_GCMineFirstOpCell_MY7.viewIdentifier];
    [self.tableView registerClass:QX9_GCMineBannerCell_MY7.class forCellReuseIdentifier:QX9_GCMineBannerCell_MY7.viewIdentifier];
    
    [self.tableView registerClass:QX9_GCMineSignCell_MY7.class forCellReuseIdentifier:QX9_GCMineSignCell_MY7.viewIdentifier];
    [self.tableView registerClass:QX9_GCMineSecondOpCell_MY7.class forCellReuseIdentifier:QX9_GCMineSecondOpCell_MY7.viewIdentifier];
    
    [self.tableView registerClass:UITableViewCell.class forCellReuseIdentifier:UITableViewCell.viewIdentifier];
}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
    [self requestUserInfoDetail];
}

#pragma mark - notification

#pragma mark - Notification

- (void)addNotification
{
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(purchaseVipSuccess:) name:GCNotification_IPAPurchaseVipSuccess object:nil];
}

- (void)purchaseVipSuccess:(NSNotification *)note
{
//    [self.headerV setUserInfo:MWCache.user];
}

#pragma mark - getter

- (NSArray *)styleList
{
    if(!_styleList){
        QX9_GCMineCellStyleItem_MY7 *userItems =  QX9_GCMineCellStyleItem_MY7.new;
        userItems.style = GCMineCellStyle_UserInfo;
        QX9_GCMineCellStyleItem_MY7 *numberItems =  QX9_GCMineCellStyleItem_MY7.new;
        numberItems.style = GCMineCellStyle_Numbers;
      

        QX9_GCMineCellStyleItem_MY7 *vipItems =  QX9_GCMineCellStyleItem_MY7.new;
        vipItems.style = GCMineCellStyle_Vip;
        QX9_GCMineCellStyleItem_MY7 *rechargeItems =  QX9_GCMineCellStyleItem_MY7.new;
        rechargeItems.style = GCMineCellStyle_RechareShare;
    
        QX9_GCMineCellStyleItem_MY7 *firstOpItems =  QX9_GCMineCellStyleItem_MY7.new;
        firstOpItems.style = GCMineCellStyle_FirstOperaion;
        QX9_GCMineCellStyleItem_MY7 *bannerItems =  QX9_GCMineCellStyleItem_MY7.new;
        bannerItems.style = GCMineCellStyle_Banner;
        
        
        QX9_GCMineCellStyleItem_MY7 *signItems =  QX9_GCMineCellStyleItem_MY7.new;
        signItems.style = GCMineCellStyle_Sign;
        QX9_GCMineCellStyleItem_MY7 *secondOpItems =  QX9_GCMineCellStyleItem_MY7.new;
        secondOpItems.style = GCMineCellStyle_SecondOperation;
        
        _styleList = @[userItems,numberItems,vipItems,rechargeItems,firstOpItems,bannerItems,signItems,secondOpItems];
    }
    
    return _styleList;
}


#pragma mark - <UITableViewDelegate, UITableViewDataSource>

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.styleList.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    QX9_GCMineCellStyleItem_MY7 *items = self.styleList[section];
    if(items.lists.count >0){
        return items.lists.count;
    }
    return 1;
}



- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
   
    QX9_GCMineCellStyleItem_MY7 *items = self.styleList[indexPath.section];
    
    switch (items.style) {
        case GCMineCellStyle_UserInfo:
        {
            QX9_GCMineUserInfoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineUserInfoCell_MY7.viewIdentifier forIndexPath:indexPath];
            [cell updateCell:MWCache.user];
            WeakSelf(self);
            cell.operationHandler = ^(GCMineOption option) {
                [weakself mineActions:option];
            };
            return cell;
        }
            break;
        case GCMineCellStyle_Numbers:
        {
            QX9_GCMineNumberInfoCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineNumberInfoCell_MY7.viewIdentifier forIndexPath:indexPath];
            [cell updateCell:self.pageInfo];
            WeakSelf(self);
            cell.operationHandler = ^(GCMineOption option) {
                [weakself mineActions:option];
            };
            return cell;
           
        }
            break;
       
        case GCMineCellStyle_Vip:
        {
            QX9_GCMineVipCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineVipCell_MY7.viewIdentifier forIndexPath:indexPath];
            WeakSelf(self);
            cell.operationHandler = ^(GCMineOption option) {
                [weakself mineActions:option];
            };
            return cell;

        }
            break;
        case GCMineCellStyle_RechareShare:
        {
            QX9_GCMineRechargeShareCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineRechargeShareCell_MY7.viewIdentifier forIndexPath:indexPath];
            return cell;
        }
            break;
        case GCMineCellStyle_FirstOperaion:{
            
            QX9_GCMineFirstOpCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineFirstOpCell_MY7.viewIdentifier forIndexPath:indexPath];
            return cell;
        }
            
        case GCMineCellStyle_Banner:{
            QX9_GCMineBannerCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineBannerCell_MY7.viewIdentifier forIndexPath:indexPath];
            return cell;
        }
            break;
        case GCMineCellStyle_Sign:
        {
            
            QX9_GCMineSignCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineSignCell_MY7.viewIdentifier forIndexPath:indexPath];
            return cell;
        }
            break;
        case GCMineCellStyle_SecondOperation:{
            
            QX9_GCMineSecondOpCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineSecondOpCell_MY7.viewIdentifier forIndexPath:indexPath];
            return cell;
        }
            break;
            
        default:
            break;
    }

    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:UITableViewCell.viewIdentifier forIndexPath:indexPath];
    return cell;
    
}



- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCMineCellStyleItem_MY7 *items = self.styleList[indexPath.section];
    return items.cellHeight;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
   
}


#pragma mark - 网络请求

- (void)requestData
{
    [self requestUserInfoDetail];
    [self requestNumberInfo];
   
}

- (void)requestUserInfoDetail
{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
        }
        [weakself.tableView reloadData];
        
    }]getUserInfoDetailWithUserId:MWCache.user.userId access:NO];
}

- (void)requestNumberInfo
{
    WeakSelf(self);
    [[[self.api makeDataClass:[QX9_GCMyPageModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.pageInfo  = response.data;
           
            if (self.pageInfo.beVisited > 0) {
                //红点
               // [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:GCBadgeTypeRedDot num:model.beVisited];
            }
            [self.tableView reloadData];
            
        } else {
           // MWToast.showMsg(response.msg);
        }
    }] getMyPage];
}

#pragma mark - actions
- (void)mineActions:(GCMineOption)option
{
    switch (option) {
        case GCMineOption_Knapsack:
        {
            QX9_GCKnapsackViewController_MY7 * vc = [[QX9_GCKnapsackViewController_MY7 alloc] initWithIndex:0];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Recharge:
        {
            QX9_GCRechargeViewController_MY7 * vc = [[QX9_GCRechargeViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Income:
        {
            QX9_GCIncomeViewController_MY7 *vc = [[QX9_GCIncomeViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Share:
        {
            UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
            [self.navigationController pushViewController:shareVc animated:YES];
        }
            
            break;
        case GCMineOption_DayTask:
        {
           // [self signInAction];
            QX9_GCTaskViewController_MY7 * vc = [[QX9_GCTaskViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Certification:
        {
            QX9_GCAuthViewController_MY7 * vc = [[QX9_GCAuthViewController_MY7 alloc] init];
            
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Location:
        {
            QX9_GCRoamSettingViewController_MY7 * vc = [[QX9_GCRoamSettingViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Surport:
        {
            [GCMineModuleService pushCustomerServiceViewController];
        }
            
            break;
        case GCMineOption_Settings:
        {
            QX9_GCSettingViewController_MY7 * vc = [[QX9_GCSettingViewController_MY7 alloc] init];
            
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_Report:
        {
            [self.navigationController pushViewController:GCReportModuleService.getReportCenterViewController animated:YES];
        }
            
            break;
        case GCMineOption_Help:
        {
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getHelpUrlWithType:GCMineHelpTypeHome questionId:0]];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_UserHead:
        case GCMineOption_EditUserInfo:
        {
            QX9_GCUserInfoViewController_MY7 * vc = [[QX9_GCUserInfoViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;
        case GCMineOption_OpenVip:{
            QX9_GCOpenVIPViewController_MY7 * vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCMineOption_VisitMe:{
            
            QX9_GCHistoryViewController_MY7 * vc = [[QX9_GCHistoryViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
           
            break;
            
        case GCMineOption_SignIn:
        {
            [self signInAction];
        }
            break;
            
        default:
            break;
    }
}

- (void)signInAction
{
    
}



@end
