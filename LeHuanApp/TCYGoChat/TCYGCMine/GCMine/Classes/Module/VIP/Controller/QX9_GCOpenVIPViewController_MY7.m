//
//  GCOpenVIPViewController.m
//  AFBrowser
//
//  Created by Apple on 2023/4/6.
//

#import "QX9_GCOpenVIPViewController_MY7.h"
#import "QX9_GCVipTopBgCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCVipProductsCell_MY7.h"
#import "QX9_GCVipBtnCell_MY7.h"
#import "QX9_GCVipPrivilegeCell_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCRechargeOrderPreModel.h>
#import <GCPublic/QX9_GCIAPManager_MY7.h>
#import <QxReportSDK/QXPublic.h>
#import "QX9_GCCommonProtocolView_MY7.h"
#import "QX9_GCPayAlertView_MY7.h"
#import <MWThirdShare/MWShareAuthManager.h>
#import "MWSystemTool.h"
#import "QX9_GCAlipayManager_MY7.h"
typedef enum : NSUInteger {
    GCVIPCellTopBg, ///<顶部背景
    GCVIPCellProducts, //可以购买的商品
    GCVIPCellProtocol, //用户协议
    GCVIPCellOpenBtn, //开通按钮
    GCVIPCellPrivilege, //享有特权

} GCVIPCellType;

@interface QX9_GCOpenVIPViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView               *tableView;

@property (nonatomic, strong) NSMutableArray *dataArr;
@property (nonatomic, strong) NSMutableArray *productList;
@property (nonatomic, assign) NSInteger currentIndex;
//@property (nonatomic, strong) MWToast * toast;
//@property (nonatomic, strong) QX9_GCVipProductModel_MY7 *currentModel;

// 当前支付方式 0，没有选择 1：微信 2: 支付宝
@property (nonatomic, assign) NSInteger  currentPayIndex;


@end

@implementation QX9_GCOpenVIPViewController_MY7


#pragma mark - 生命周期

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.statusBarStyle = MWStatusBarStyleLightContent;
    self.currentIndex = 0;
    [self setUpData];
    [self setUpUI];
    [self requestData];
    [self addNotification];
    [QX9_GCCommonProtocolView_MY7 showMalePayProtocolView];
}

- (void)setUpUI
{
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"]  forState:UIControlStateNormal];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:backBtn];
    
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.bottom.offset(0);
    }];
}

- (void)setUpData
{
    NSDictionary *dic = @{@"type":@(GCVIPCellTopBg)};
    NSDictionary *dic1 = @{@"type":@(GCVIPCellProducts)};
    NSDictionary *dic2 = @{@"type":@(GCVIPCellOpenBtn)};
    NSDictionary *dic3 = @{@"type":@(GCVIPCellPrivilege)};
    [self.dataArr addObject:dic];
    [self.dataArr addObject:dic1];
    [self.dataArr addObject:dic2];
    [self.dataArr addObject:dic3];
}

//返回事件
- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - notification

- (void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(purchaseVipSuccessNotification:) name:GCNotification_MessageRechrgeSuccess object:nil];
}

- (void)purchaseVipSuccessNotification:(NSNotification *)note
{
    [self paySuccess];
}


#pragma mark - data

- (void)requestData
{
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {

        [self getProductList];
        
    }] getUserInfoDetailWithUserId:MWCache.user.userId access:NO];
}

- (void)getProductList
{
    //同步我的信息
    @weakify(self);
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        if(![response.data isKindOfClass:[NSArray class]]){
            return;
        }
        
        NSArray *list = [NSArray yy_modelArrayWithClass:QX9_GCVipProductModel_MY7.class json:response.data];
        [self.productList removeAllObjects];
        [self.productList addObjectsFromArray:list];
        if(self.productList.count > 0){
            QX9_GCVipProductModel_MY7 *model = self.productList.firstObject;
            model.hasSelect = YES;
        }
        [self.tableView reloadData];
        
    }]getVipProductList];
    
    
   

}

- (QX9_GCVipProductModel_MY7 *)currentVipModel
{
    if(self.productList.count && self.productList.count -1 >= self.currentIndex){
        return self.productList[self.currentIndex];
    }
    return nil;
}

#pragma mark - getter

- (NSMutableArray *)dataArr
{
    if(!_dataArr){
        _dataArr = [NSMutableArray array];
    }
    return _dataArr;
}

- (NSMutableArray *)productList
{
    if(!_productList){
        _productList = [NSMutableArray array];
    }
    return _productList;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.backgroundColor = UIColor.whiteColor;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.showsVerticalScrollIndicator = NO;
        [_tableView registerClass:QX9_GCVipTopBgCell_MY7.class forCellReuseIdentifier:@"GCVipTopBgCell"];
        [_tableView registerClass:QX9_GCVipProductsCell_MY7.class forCellReuseIdentifier:@"GCVipProductsCell"];
        [_tableView registerClass:UITableViewCell.class forCellReuseIdentifier:@"UITableViewCell"];
        [_tableView registerClass:QX9_GCVipBtnCell_MY7.class forCellReuseIdentifier:@"GCVipBtnCell"];
        [_tableView registerClass:QX9_GCVipPrivilegeCell_MY7.class forCellReuseIdentifier:@"GCVipPrivilegeCell"];
        
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if(@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
    }
    return _tableView;
}

#pragma mark UITableViewDelegate && UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    NSDictionary *dic = self.dataArr[indexPath.row];

    NSInteger type = [dic[@"type"] intValue];

    if(type == GCVIPCellTopBg){
        QX9_GCVipTopBgCell_MY7 *bgCell = [tableView dequeueReusableCellWithIdentifier:@"GCVipTopBgCell" forIndexPath:indexPath];
        [bgCell updateCellInfo];

        return bgCell;

    }else if(type == GCVIPCellProducts){
        QX9_GCVipProductsCell_MY7 *productsCell = [tableView dequeueReusableCellWithIdentifier:@"GCVipProductsCell" forIndexPath:indexPath];
        [productsCell updateItems:self.productList];

        @weakify(self);
        productsCell.updateIndex = ^(NSInteger index) {
            @strongify(self);
            self.currentIndex = index;
            [self.tableView reloadData];
        };

        return productsCell;
    }else if(type == GCVIPCellOpenBtn){
        QX9_GCVipBtnCell_MY7 *btnCell = [tableView dequeueReusableCellWithIdentifier:@"GCVipBtnCell" forIndexPath:indexPath];

        QX9_GCVipProductModel_MY7 *vipModel = [self currentVipModel];

        [btnCell updateItems:vipModel];
    
        WeakSelf(self)
        btnCell.purchaseAction = ^{
           // QX9_GCVipProductModel_MY7 *product = [weakself currentVipModel];
           // [weakself startPayOrderWithProduct:product];
            [weakself showPayAlertView];
           
        };

        return btnCell;
    }else if(type == GCVIPCellPrivilege){
        QX9_GCVipPrivilegeCell_MY7 *privilegeCell = [tableView dequeueReusableCellWithIdentifier:@"GCVipPrivilegeCell" forIndexPath:indexPath];
        return privilegeCell;
    }else{
        UITableViewCell *bgCell = [tableView dequeueReusableCellWithIdentifier:@"UITableViewCell" forIndexPath:indexPath];
        return bgCell;
    }
    


}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    NSDictionary *dic = self.dataArr[indexPath.row];
    NSInteger type = [dic[@"type"] intValue];
    
    if(type == GCVIPCellTopBg){
        
        QX9_GCVipTopBgCell_MY7 *bgCell = [tableView dequeueReusableCellWithIdentifier:@"GCVipTopBgCell"];

        return [bgCell cellHeight];
        
    }else if(type == GCVIPCellProducts){
        return [QX9_GCVipProductsCell_MY7 cellHeight];
        
    }else if(type == GCVIPCellOpenBtn){
        
        return 100;
    }else if(type == GCVIPCellPrivilege){
        return [QX9_GCVipPrivilegeCell_MY7 cellHeight];
    }else{
        return 0;
    }
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {


}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section
{
    return [UIView new];
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    return [UIView new];
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    
    return CGFLOAT_MIN;
}
- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {

    return CGFLOAT_MIN;
}


//隐藏多余的cell分割线
- (void)setExtraCellLineHidden: (UITableView *)tableView{
  
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
}

#pragma mark 开始购买商品

/// 购买贵族
/// @param product 商品
- (void)startOldPayOrderWithProduct:(QX9_GCVipProductModel_MY7 *)product {
    //MWToast.showHud();
    if(!product){
        return;
    }
   // self.toast =  MWToast.duration(0).showHud();
    
    MWToast.showHud();
    GCLog(@"购买的商品：%@",product.name);
    WeakSelf(self);
    [[[[GCApi.api makeDataClass:GCRechargeOrderPreModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        GCRechargeOrderPreModel *model = response.data;
        [self postQxAddOrder:model.orderNo];
        
        [[QX9_GCIAPManager_MY7 defaultManager] buyWithType:GCIAPProductType_Nobility orderID:model.orderNo productID:product.iapId respone:^(BOOL isSuccess, GCIAPManagerModel *respModel, NSError *error, GCCheckServiceCallBack callback) {
            if (isSuccess) {
                //支付校验
                [[GCApi.api makeCompletionHandler:^(MWResponseModel *responseCheck) {
                    [MWToast clear];
                    
                    if (!responseCheck.isSuccess) {
                        if(callback) callback(response.code == GCResponseCodeFailedIAPServiceCheck);
                        [MWAlerter alertPaySuccess:NO title:@"没有查询到支付结果" des:responseCheck.msg closeAction:nil];
                        return;
                    }
                    
                    if(callback)  callback(YES);
                    
                    [weakself paySuccess];
                    //[weak_self.toast hide];
                    

                }] nobleIapVerWithReceiptData:respModel.receiptString orderNo:respModel.orderId transactionID:respModel.transactionID];
            } else {

                if (error.code == 2) {
                    MWToast.showMsg(@"用户取消支付");
                } else {
                    MWToast.showMsg(@"支付失败");//(error.userInfo[@"NSLocalizedDescription"]);
                }
               // [self.toast hide];
                [MWToast clear];
            }
        }];
    }] makeFailureHandler:^(MWResponseModel *response) {
        //[self.toast hide];
        [MWToast clear];
        
        MWToast.showMsg(response.msg);
    }] getVipOrderInfoWithMethod:GCRechargeMethodTypeIap productID:product.aId productUpdateTime:ServerTimestamp targetUserId:self.targetUserId];
}



/// 购买商品
- (void)startPayOrderWithProduct:(NSInteger)payWay {
    //MWToast.showHud();
     QX9_GCVipProductModel_MY7 *product = [self currentVipModel];
    if(!product){
        MWToast.show(@"请选择商品");
        return;
    }
    GCRechargeMethodType methodType = (self.currentPayIndex == 1) ? GCRechargeMethodTypeWX :GCRechargeMethodTypeAli;
    
    MWToast.showHud();
    WeakSelf(self);
    [[[[GCApi.api makeDataClass:GCRechargeOrderPreModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        [MWToast clear];
        GCRechargeOrderPreModel *model = response.data;
        [self postQxAddOrder:model.orderNo];
        [self pushToWXOrZfb:model];

    }] makeFailureHandler:^(MWResponseModel *response) {
        //[self.toast hide];
        [MWToast clear];
        
        MWToast.showMsg(response.msg);
    }] getVipOrderInfoWithMethod:methodType productID:product.aId productUpdateTime:ServerTimestamp targetUserId:self.targetUserId];
}




- (void)pushToWXOrZfb:(GCRechargeOrderPreModel *)model
{
    if(self.currentPayIndex == 1){
        //微信
        if(!model.wechatParam){
            MWToast.show(@"获取微信参数错误");
            return;
        }
        
        [[MWShareAuthManager defaultManager] wxPayWithParames:[model.wechatParam yy_modelToJSONObject] response:^(BOOL success, NSError * _Nonnull error) {
            
            if(!success){
//                MWToast.show(error.description ?: @"支付失败");
                MWToast.show(@"支付失败");
                return;
            }
        }];
    }else{
        // 支付宝
        if(!model.alipayResult || model.alipayResult.length == 0){
            MWToast.show(@"获取支付宝参数错误");
            return;
        }
        if ([model.alipayResult hasPrefix:@"https"] || [model.alipayResult hasPrefix:@"http"]) {
            [MWSystemTool openURL:model.alipayResult completion:^(BOOL success) {
                
            }];
        }else{
            [QX9_GCAlipayManager_MY7 addAlipayWithInfo:model.alipayResult];
        }
    }
}


- (void)paySuccess
{
    [MWAlerter alertPaySuccess:YES title:@"支付成功" des:@"购买Vip成功" closeAction:nil];
    //同步我的信息
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess /*&& !self.isSendMode*/) {
           // self.rightBtn.hidden = NO;
            [self.tableView reloadData];
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_IPAPurchaseVipSuccess object:nil];
        }
        
    }] getUserInfoDetailWithUserId:MWCache.user.userId access:NO];
}

- (void)postQxAddOrder:(NSString *)orderNo
{
    
    QX9_GCVipProductModel_MY7 *product = self.productList[self.currentIndex];
   
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dict[@"username"] = @(MWCache.user.userId).stringValue;
    dict[@"pay_type"] = @"21";
    dict[@"role_id"] = @(MWCache.user.userId).stringValue;
    dict[@"role_name"] = MWCache.user.nickname ?: @"";
    
    dict[@"cp_trade_sn"] = orderNo ?: @"";
    dict[@"commodity_id"] = @(product.aId).stringValue ?: @"";
    dict[@"commodity"] = product.name ?: @"";
    dict[@"money"] = @(product.targetPrice);
    QX_SDK_ORDER(dict);
}

#pragma mark - actions

- (void)showPayAlertView
{
    [QX9_GCPayAlertView_MY7 showPayView:^(NSInteger payWay) {
        self.currentPayIndex = payWay;
        [self startPayOrderWithProduct:payWay];
    }];
}



@end
