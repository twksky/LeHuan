//
//  QX9_GCMainMineViewController_MY7.m
//  GCMine
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMainMineViewController_MY7.h"
#import "QX9_GCMineHomeHeader.h"

#import "QX9_GCEditInfoViewController_MY7.h"
#import "GCPublic.h"
#import "GCApi+Mine.h"
#import "MWCache+MemoryAndDisk.h"

#import "QX9_GCPersonPageViewController_MY7.h"

#import "QX9_GCSettingViewController_MY7.h"





#import "GCBannerListModel.h"
#import "MWCache+Memory.h"

#import "MWCache+Disk.h"
#import "GCAccostViewController.h"

#import "GCApi+Public.h"

#import "QX9_GCMineListTitleCell_MY7.h"

@interface QX9_GCMainMineViewController_MY7 ()
@property (nonatomic,strong)NSArray<QX9_GCMineCellStyleItem_MY7*> *styleList;
@property (nonatomic,strong)QX9_GCMyPageModel_MY7 *pageInfo;
@property (nonatomic,strong)GCBannerListModel *bannerList;
@property (nonatomic,strong)QX9_GCMineCellStyleItem_MY7 *bannerItem;
//@property (nonatomic,strong)QX9_GCVisitMeInfo_MY7 *visitMeInfo;
@property (nonatomic,strong) QX9_GCMineNumberInfoCell_MY7 *numberInfoCell;

@end

@implementation QX9_GCMainMineViewController_MY7

#pragma mark - getter

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.hidesNavigationBar = YES;
    [self setUI];
    [self requestData];
    
    [self addNotification];
    
#if DEBUG
    [self showTestView];
#endif
    

}

- (void)setUI
{
    self.view.backgroundColor = UIColor.whiteColor;

    self.tableView.backgroundColor = [UIColor clearColor];
   
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - TabBar_H);
    }];
    self.tableView.scrollsToTop = NO;
    [self.tableView registerClass:QX9_GCMineUserInfoCell_MY7.class forCellReuseIdentifier:QX9_GCMineUserInfoCell_MY7.viewIdentifier];
    [self.tableView registerClass:QX9_GCMineNumberInfoCell_MY7.class forCellReuseIdentifier:QX9_GCMineNumberInfoCell_MY7.viewIdentifier];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    
    [self.tableView registerClass:QX9_GCMineRechargeShareCell_MY7.class forCellReuseIdentifier:QX9_GCMineRechargeShareCell_MY7.viewIdentifier];
    
    [self.tableView registerClass:QX9_GCMineFirstOpCell_MY7.class forCellReuseIdentifier:QX9_GCMineFirstOpCell_MY7.viewIdentifier];
    [self.tableView registerClass:QX9_GCMineBannerCell_MY7.class forCellReuseIdentifier:QX9_GCMineBannerCell_MY7.viewIdentifier];
    
    
    [self.tableView registerClass:QX9_GCMineListOpCell_MY7.class forCellReuseIdentifier:QX9_GCMineListOpCell_MY7.viewIdentifier];
    
    [self.tableView registerClass:QX9_GCMineListTitleCell_MY7.class forCellReuseIdentifier:QX9_GCMineListTitleCell_MY7.viewIdentifier];
    
    
    
    [self.tableView registerClass:UITableViewCell.class forCellReuseIdentifier:UITableViewCell.viewIdentifier];
    WeakSelf(self);
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self);
       // [self setupDataIsFooter:NO];
        [self requestUserInfoDetail];
        [self requestVisiteMeInfo];
    }];
    
   // [self.tableView.mj_header beginRefreshing];
}


- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
   // [self requestUserInfoDetail];
    [self getStyleList];
    [self.tableView reloadData];
}



#pragma mark - notification

#pragma mark - Notification

- (void)addNotification
{

    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(requestVisiteMeSuccess:) name:GCNotification_RequestVisitMeSuccess object:nil];
}

- (void)requestVisiteMeSuccess:(NSNotification *)note
{
    [self requestVisiteMeInfo];
}

#pragma mark - getter
- (NSArray *)getStyleList
{

    QX9_GCMineCellStyleItem_MY7 *userItems =  QX9_GCMineCellStyleItem_MY7.new;
    userItems.style = GCMineCellStyle_UserInfo;
    
    QX9_GCMineCellStyleItem_MY7 *numberItems =  QX9_GCMineCellStyleItem_MY7.new;
    numberItems.style = GCMineCellStyle_Numbers;
    
    QX9_GCMineCellStyleItem_MY7 *rechargeIncome = QX9_GCMineCellStyleItem_MY7.new;
    rechargeIncome.style = GCMineCellStyle_RechareShare;

    QX9_GCMineCellStyleItem_MY7 *firstOpItems =  QX9_GCMineCellStyleItem_MY7.new;
    firstOpItems.style = GCMineCellStyle_FirstOperaion;
    
    
    QX9_GCMineCellStyleItem_MY7 *bannerItems =  QX9_GCMineCellStyleItem_MY7.new;
    bannerItems.style = GCMineCellStyle_Banner;
    _bannerItem = bannerItems;
    
    /*
    QX9_GCMineCellStyleItem_MY7 *titleItem =  QX9_GCMineCellStyleItem_MY7.new;
    titleItem.style = GCMineCellStyle_SecondTitle;
   */
    
    QX9_GCMineCellStyleItem_MY7 *secondOpItems =  QX9_GCMineCellStyleItem_MY7.new;
    secondOpItems.style = GCMineCellStyle_SecondOperation;
    secondOpItems.lists = [self secoondOpList];
    if([MWCache.user isKai]){
        _styleList = @[userItems,numberItems,rechargeIncome,firstOpItems,bannerItems,secondOpItems];
    }else{
        if(MWCache.user.isFemale){
            _styleList = @[userItems,secondOpItems];
        }else{
            _styleList = @[userItems,rechargeIncome,secondOpItems];
        }

    }
    
    
    return _styleList;
}

- (NSArray *)secoondOpList
{
    NSMutableArray *secoondArray = [NSMutableArray array];
    
    QX9_GCMineOperationItem_MY7 *reportItem = QX9_GCMineOperationItem_MY7.new;
    reportItem.imgName = @"mine_report";
    reportItem.opName = @"举报中心";
    reportItem.option = GCMineOption_Report;
    [secoondArray addObject:reportItem];
    
    
    QX9_GCMineOperationItem_MY7 *locationsItem = QX9_GCMineOperationItem_MY7.new;
    locationsItem.imgName = @"mine_location";
    locationsItem.opName = @"位置隐藏";
    locationsItem.option = GCMineOption_Location;
    if([MWCache.user isKai]){
        [secoondArray addObject:locationsItem];
    }
    
    QX9_GCMineOperationItem_MY7 *helpItem = QX9_GCMineOperationItem_MY7.new;
    helpItem.imgName = @"mine_help";
    helpItem.opName = @"帮助反馈";
    helpItem.option = GCMineOption_Help;
    [secoondArray addObject:helpItem];
    
    QX9_GCMineOperationItem_MY7 *settingItem = QX9_GCMineOperationItem_MY7.new;
    settingItem.imgName = @"mine_setting";
    settingItem.opName = @"我的设置";
    settingItem.option = GCMineOption_Settings;
    settingItem.lastIndex = YES;
    
    if (MWCache.user.isFemale) {
       
        QX9_GCMineOperationItem_MY7 *authItem = QX9_GCMineOperationItem_MY7.new;
        authItem.imgName = @"mine_auth";
        authItem.opName = @"我的认证";
        authItem.option = GCMineOption_Certification;
        
        QX9_GCMineOperationItem_MY7 *accostItem = QX9_GCMineOperationItem_MY7.new;
        accostItem.imgName = @"mine_op_accost";
        accostItem.opName = @"自定义搭讪语";
        accostItem.option = GCMineOption_Accost;
        
        /*
        QX9_GCMineOperationItem_MY7 *supportItem = QX9_GCMineOperationItem_MY7.new;
        supportItem.imgName = @"mine_support";
        supportItem.opName = @"客服";
        supportItem.option = GCMineOption_Surport;
       */
        
        QX9_GCMineOperationItem_MY7 *rechargeItem = QX9_GCMineOperationItem_MY7.new;
        rechargeItem.imgName = @"mine_recharge";
        rechargeItem.opName = @"充值";
        rechargeItem.option = GCMineOption_Recharge;
        
        return @[rechargeItem,accostItem,helpItem,authItem,reportItem,locationsItem,settingItem];
    }else{
        
    }
    
    
    QX9_GCMineOperationItem_MY7 *authItem = QX9_GCMineOperationItem_MY7.new;
    authItem.imgName = @"mine_auth";
    authItem.opName = @"我的认证";
    authItem.option = GCMineOption_Certification;
    [secoondArray addObject:authItem];
    
    
    QX9_GCMineOperationItem_MY7 *incomeItem = QX9_GCMineOperationItem_MY7.new;
    incomeItem.imgName = @"mine_income";
    incomeItem.opName = @"收益";
    incomeItem.option = GCMineOption_Income;
    if([MWCache.user isKai]){
        [secoondArray addObject:incomeItem];
    }
    
    
    [secoondArray addObject:settingItem];
   
    return secoondArray;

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


- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    return 0;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section
{
    QX9_GCMineCellStyleItem_MY7 *items = self.styleList[section];
    if(items.lists.count >0){
        return 0;
    }
    return 0;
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
            //[cell updateVisitMeInfo:self.visitMeInfo];
            
            WeakSelf(self);
            cell.operationHandler = ^(GCMineOption option) {
                [weakself mineActions:option];
            };
            _numberInfoCell = cell;
            
            return cell;
           
        }
            break;
        case GCMineCellStyle_RechareShare:
        {
            QX9_GCMineRechargeShareCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineRechargeShareCell_MY7.viewIdentifier forIndexPath:indexPath];
            WeakSelf(self);
            cell.operationHandler = ^(GCMineOption option) {
                [weakself shareRechageOp:option];
            };
            return cell;
        }
            break;
        
        case GCMineCellStyle_FirstOperaion:{
            
            QX9_GCMineFirstOpCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineFirstOpCell_MY7.viewIdentifier forIndexPath:indexPath];
            WeakSelf(self);
            cell.operationHandler = ^(GCMineOption option) {
                [weakself firstOpActions:option];
            };
            return cell;
        }
            
        case GCMineCellStyle_Banner:{
            QX9_GCMineBannerCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineBannerCell_MY7.viewIdentifier forIndexPath:indexPath];
            [cell updateBannerView:self.bannerList];
            
            if(self.bannerList && self.bannerList.banners){
                cell.hidden = NO;
            }else{
                cell.hidden = YES;
            }
            return cell;
        }
            break;
            
        case GCMineCellStyle_SecondTitle:{
            
        
            QX9_GCMineListTitleCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineListTitleCell_MY7.viewIdentifier forIndexPath:indexPath];
            return cell;
            
        }
            break;
            
       
        case GCMineCellStyle_SecondOperation:{
        
            QX9_GCMineOperationItem_MY7 *mineOp = items.lists[indexPath.row];
            
            QX9_GCMineListOpCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:QX9_GCMineListOpCell_MY7.viewIdentifier forIndexPath:indexPath];
            [cell updateCell:mineOp];
            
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
    if(items.style == GCMineCellStyle_Banner){
        if(self.bannerList && self.bannerList.banners){
            return items.cellHeight;
        }else{
            return 0;
        }
    }
    return items.cellHeight;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    QX9_GCMineCellStyleItem_MY7 *items = self.styleList[indexPath.section];
   
    
    if(items.style == GCMineCellStyle_SecondOperation ){
        QX9_GCMineOperationItem_MY7 *mineOp = items.lists[indexPath.row];
        [self mineActions:mineOp.option];
    }
    
}


#pragma mark - 网络请求

- (void)requestData
{
    [self requestUserInfoDetail];
    
    [self requestNumberInfo];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self requestBannerData];
        [self requestVisiteMeInfo];
    });
   
}

- (void)requestUserInfoDetail
{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        [weakself.tableView.mj_header endRefreshing];
        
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
            self.pageInfo  = [QX9_GCMyPageModel_MY7 yy_modelWithJSON:response.responseObject];
           
            if (self.pageInfo.beVisited > 0) {
                //红点
               // [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:GCBadgeTypeRedDot num:model.beVisited];
            }
            [self.tableView reloadData];
            
        } else {
           // [Global_lh_Current_VC.view showmsg:(response.msg)];
        }
    }] getMyPage];
}

- (void)requestVisiteMeInfo
{
    WeakSelf(self);
    [[[self.api makeDataClass:QX9_GCVisitMeInfo_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCVisitMeInfo_MY7* visitMeInfo = [QX9_GCVisitMeInfo_MY7 yy_modelWithJSON:response.responseObject];
            [weakself.numberInfoCell updateVisitMeInfo:visitMeInfo];
        }
    }]getVisiteMeInfo];
}

/// 获取banner
- (void)requestBannerData {
    WeakSelf(self);
    [[[self.api  makeDataClass:[GCBannerListModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.bannerList = [GCBannerListModel yy_modelWithJSON:response.responseObject];
        }
        
        self.bannerItem.hiddenCell = (self.bannerList.banners.count <= 0);
        
        [self.tableView reloadData];
    }] getBannerListWithType:GCBannerType_mine];
}



/// 我的红点
+ (void)getMineTabPoint {
    [[[[GCApi new] makeDataClass:[QX9_GCMyPageModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCMyPageModel_MY7 * model = [QX9_GCMyPageModel_MY7 yy_modelWithJSON:response.responseObject];
            //红点
            [[GCUnreadService shareInstance] updateWithBusinessType:GCUnreadBusinessTypeMineVisitMeAttention badgeType:model.beVisited ? GCBadgeTypeRedDot : GCBadgeTypeNone num:model.beVisited];
            
        }
    }] getMyPage];
}




#pragma mark - actions

- (void)shareRechageOp:(GCMineOption)option
{
   
}

- (void)firstOpActions:(GCMineOption)option
{
    
    switch (option) {
       
        case GCMineOption_Beauty:
        {
            UIViewController * beautyVc = [GCRtcModuleService getBeautySettingViewController];
            beautyVc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:beautyVc animated:YES];
        }
            
            break;
        case GCMineOption_Certification:
        {

        }
            
            break;
       
            
        case GCMineOption_Surport:{
            [GCMineModuleService pushCustomerServiceViewController];
            
        }
            break;
            
        case GCMineOption_Share:{

        }
            break;
            
        case GCMineOption_Accost:{
            
            GCAccostViewController *accostVC = [GCAccostViewController new];
            accostVC.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:accostVC animated:YES];
        }
            break;
            
        default:
            break;
    }
}



- (void)mineActions:(GCMineOption)option
{
    if (option == GCMineOption_Recharge) {
      
    }

    switch (option) {
        case GCMineOption_Location:
        {
            
        }
            
            break;
        case GCMineOption_Surport:
        {
            [GCMineModuleService pushCustomerServiceViewController];
        }
            
            break;
       
        case GCMineOption_Report:
        {
           
        }
            
            break;
        case GCMineOption_Help:
        {

        }
            
            break;
        case GCMineOption_UserHead:
        case GCMineOption_EditUserInfo:
        {
            QX9_GCPersonPageViewController_MY7 * vc = [[QX9_GCPersonPageViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
            
//            QX9_GCEditInfoViewController_MY7 * vc = [[QX9_GCEditInfoViewController_MY7 alloc] init];
//            vc.hidesBottomBarWhenPushed = YES;
//            [self.navigationController pushViewController:vc animated:YES];
        }
            
            break;

        case GCMineOption_VisitMe:{
            //QX9_GCHistoryViewController_MY7

        }
            break;
            
        case GCMineOption_SignIn:
        {
            [self signInAction];
        }
            break;
            
        case GCMineOption_Accost:{
            GCAccostViewController *accostVC = [GCAccostViewController new];
            accostVC.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:accostVC animated:YES];
        }
            break;
        case  GCMineOption_Recharge:{
            
        }
            break;
            
        case GCMineOption_Certification:{

        }
            break;
            
        case GCMineOption_Income:{

        }
            break;
            
        case GCMineOption_Share:{

        }
            break;
        case GCMineOption_Settings:{
            QX9_GCSettingViewController_MY7 * vc = [[QX9_GCSettingViewController_MY7 alloc] init];
            vc.hidesBottomBarWhenPushed = YES;
            [self.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        default:
            break;
    }
}

- (void)signInAction
{
    
}


- (void)showTestView
{
  
    [self showRtcAlertVC];
}


- (void)showRtcAlertVC
{
  
   
}



@end
