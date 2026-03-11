//
//  GCRechargeViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCRechargeViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCRechargeModel.h>
#import "QX9_GCCoinRecordViewController_MY7.h"
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import <GCPublic/QX9_GCIAPManager_MY7.h>

#import <GCPublic/GCRechargeOrderPreModel.h>
#import "QX9_GCRechargeTableViewCell_MY7.h"
#import "QX9_GCRechargeTableHeaderView_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <QxReportSDK/QXPublic.h>
#import "QX9_GCCommonProtocolView_MY7.h"
#import "UIButton+Extension.h"
#import <MWThirdShare/MWShareAuthManager.h>
#import "MWSystemTool.h"
#import "QX9_GCAlipayManager_MY7.h"

@interface QX9_GCRechargeViewController_MY7 ()

/// 充值数据
@property (nonatomic, strong) GCRechargeModel * model;

/// 选中的
@property (nonatomic, strong) GCRechargeItemModel * selItem;

@property (nonatomic, strong) MWToast *mwtost;
//footerView
@property (nonatomic, strong) UIView *footerView;
//headerView
@property (nonatomic, strong) QX9_GCRechargeTableHeaderView_MY7 *headerView;

@property (nonatomic ,strong) NSMutableArray *payBtns;

// 当前支付方式 0，没有选择 1：微信 2: 支付宝
@property (nonatomic, assign) NSInteger  currentPayIndex;


@end

@implementation QX9_GCRechargeViewController_MY7

- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    //刷新列表数据
    [self setDataIsCheck:NO completeBlk:nil];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.currentPayIndex = 0;
    self.removeOtherSameControllers = YES;
    [self setupView];
    [self setDataIsCheck:NO completeBlk:nil];
    [QX9_GCCommonProtocolView_MY7 showMalePayProtocolView];
    [self addNotification];
}

- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    
    [self.navigationController.navigationBar setTitleTextAttributes:@{NSForegroundColorAttributeName : GCColor_Text1, NSFontAttributeName : GCFont_Semibold(18)}];
}

/// 获取数据
/// @param isCheck 是否充值校验，如果为校验 需要判断选中的是否有效
- (void)setDataIsCheck:(BOOL)isCheck completeBlk:(void(^)(void))completeBlk {
    __weak typeof(self) weakSelf = self;
    
    if (!isCheck) {
        self.selItem = nil;
    }
    
    //获取充值类型数据
    [[[self.api makeDataClass:[GCRechargeModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCRechargeModel * model = response.data;
            weakSelf.model = model;
            weakSelf.headerView.balanceLab.text = @(weakSelf.model.coinBl/100).stringValue;
            weakSelf.headerView.fakeBalanceLab.text = @(weakSelf.model.fakeCoinBl/100).stringValue;

            [weakSelf.tableView reloadData];
            
            if (isCheck && weakSelf.selItem && weakSelf.model.products.count) {
                //验证数据是否还在
                NSPredicate * pre = [NSPredicate predicateWithFormat:@"productId=%d",weakSelf.selItem.productId];
                NSArray * arr = [weakSelf.model.products filteredArrayUsingPredicate:pre];
                if (arr.count) {
                    weakSelf.selItem = [arr firstObject];
                    !completeBlk?:completeBlk();
                } else {
                    weakSelf.selItem = [weakSelf.model.products firstObject];
                    MWToast.showMsg(@"充值已失效，请重试");
                }
                
            } else {
                if (weakSelf.model.products.count) {
                    weakSelf.selItem = [weakSelf.model.products firstObject];
                }
            }
        }
        
    }] getRechargeInfo];
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {

    self.title = @"充值金币";
    self.view.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    //    [self initNavigationItemWithTitle:@"充值金币" backgroundColor:[UIColor whiteColor] showLine:NO];
    //right
    UIButton * rightBtn = [UIButton new];
    
    [rightBtn setTitle:@"收支记录" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    [rightBtn addTarget:self action:@selector(historyAction) forControlEvents:UIControlEventTouchUpInside];
    rightBtn.titleLabel.font = GCFont_Regular(16);
    [rightBtn sizeToFit];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.bottom.offset(-SafeArea_H);
    }];
    [self.tableView registerClass:[QX9_GCRechargeTableViewCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCRechargeTableViewCell_MY7.class)];
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 240 + SafeArea_H)];;
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.tableHeaderView = self.headerView;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    [self.view addSubview:self.footerView];
    [self.footerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.mas_equalTo(0);
        make.height.mas_equalTo(220+SafeArea_H);
    }];
}


#pragma mark - notification

- (void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(rechargeSuccessNotification:) name:GCNotification_MessageRechrgeSuccess object:nil];
}

- (void)rechargeSuccessNotification:(NSNotification *)note
{
    [self showRechargeSuccessAlert];
    [self setDataIsCheck:NO completeBlk:nil];
}


- (void)showRechargeSuccessAlert
{
    //成功
    NSString * msg = [self.selItem getSuccessMsg];
    [MWAlerter alertPaySuccess:YES title:@"支付成功" des:msg closeAction:^{
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RechargeSuccess object:@{@"type":@(GCRechargeUITypeNormal)}];
        [self setDataIsCheck:NO completeBlk:nil];
    }];
    [self setDataIsCheck:NO completeBlk:nil];
}

#pragma mark - getter

- (NSMutableArray *)payBtns
{
    if(!_payBtns){
        _payBtns = [NSMutableArray array];
    }
    return _payBtns;
}

#pragma mark- Event

/// 收支记录
- (void)historyAction {
    QX9_GCCoinRecordViewController_MY7 * vc = [[QX9_GCCoinRecordViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 充值
- (void)payOldAction {
    
    BOOL enterpriseApp = YES;
    if(enterpriseApp){
        MWToast.showMsg(@"暂不支持充值");
        return;
    }
    
    
    if (self.selItem) {
        __weak typeof(self) weakSelf = self;
        //充值校验
        [self setDataIsCheck:YES completeBlk:^{
            
            MWToast.duration(0.1).showHud();
            
            WeakSelf(weakSelf);
            [[[weakSelf.api makeDataClass:[GCRechargeOrderPreModel class]] makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(weakSelf);
                if (response.isSuccess) {
                    GCRechargeOrderPreModel * model = response.data;
                    
                    
                    // 上报
                    [weakSelf postQxAddOrder:model.orderNo];
                    //支付过程成功 还未走服务端验证， 下次启动会走 GCModuleProxy + (BOOL)paySuccessToCheckFromService:(GCIAPManagerModel *)model

                    [[QX9_GCIAPManager_MY7 defaultManager] buyWithType:GCIAPProductType_Gold orderID:model.orderNo productID:weakSelf.selItem.iapProductId respone:^(BOOL isSuccess, GCIAPManagerModel *respModel, NSError *error, GCCheckServiceCallBack callback) {
                        GCLog(@" ---- buy ----  %@",isSuccess ? @"success" : error.description);
                        StrongSelf(weakSelf);
                        if (isSuccess) {
                            //支付校验
                            [[weakSelf.api  makeCompletionHandler:^(MWResponseModel *responseCheck) {

                                if (responseCheck.isSuccess) {
                                    if (callback) {
                                        callback(YES);
                                    }
                                    //成功
                                    [weakSelf showRechargeSuccessAlert];
                                    
                                } else {
                                    if (response.code == GCResponseCodeFailedIAPServiceCheck) {
                                        if (callback) {
                                            callback(YES);
                                        }
                                    } else {
                                        if (callback) {
                                            callback(NO);
                                        }
                                    }

                                    [MWAlerter alertPaySuccess:NO title:@"没有查询到支付结果" des:responseCheck.msg closeAction:^{
                                        
                                    }];
                                }
                                
                                [weakSelf.mwtost hide];
                                
                                //刷新列表数据
                                [weakSelf setDataIsCheck:NO completeBlk:nil];
                        
                                
                            }] iapVerWithReceiptData:respModel.receiptString orderNo:respModel.orderId transactionID:respModel.transactionID];
                            
                        } else {
                            if (callback) {
                                callback(NO);
                            }
                            [weakSelf.mwtost hide];
                            if (error.code == 2) {
                                MWToast.showMsg(@"用户取消支付");
                            } else {
                                MWToast.showMsg(@"支付失败");//(error.userInfo[@"NSLocalizedDescription"]);
                            }
                            
                            [weakSelf setDataIsCheck:NO completeBlk:nil];
                        }
                    }];
                    
                   
                    
                } else {
                    MWToast.show(response.msg);
                    [weakSelf.mwtost hide];
                }
                
                
                
            }] getRechargeOrderInfoWithMethod:GCRechargeMethodTypeIap productID:weakSelf.selItem.productId productUpdateTime:ServerTimestamp frontPage:@"充值界面"];
            
        }];
    }
    else {
        MWToast.showMsg(@"请选择充值金额");
    }
}


- (void)payAction{
    
    if(GCSupportPay != 1){
        MWToast.showMsg(@"暂不支持充值");
        return;
    }
    
    if(self.currentPayIndex <= 0) {
        MWToast.show(@"请选择支付方式");
        return;
    }
    
    if(!self.selItem) {
        MWToast.showMsg(@"请选择充值金额");
        return;
    }
    
    GCRechargeMethodType methodType = (self.currentPayIndex == 1) ? GCRechargeMethodTypeWX :GCRechargeMethodTypeAli;
    
    __weak typeof(self) weakSelf = self;
    //充值校验
    [self setDataIsCheck:YES completeBlk:^{
        
        MWToast.duration(0.1).showHud();
        
        WeakSelf(weakSelf);
        [[[weakSelf.api makeDataClass:[GCRechargeOrderPreModel class]] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(weakSelf);
            if (response.isSuccess) {
                [weakSelf.mwtost hide];
                
                GCRechargeOrderPreModel * model = response.data;
                // 上报
                [weakSelf postQxAddOrder:model.orderNo];
                //支付过程成功 还未走服务端验证， 下次启动会走 GCModuleProxy + (BOOL)paySuccessToCheckFromService:(GCIAPManagerModel *)mode
                // 微信和支付宝处理
                [weakSelf pushToWXOrZfb:model];
            
                
                
            } else {
                MWToast.show(response.msg);
                [weakSelf.mwtost hide];
            }
            
        }] getRechargeOrderInfoWithMethod:methodType productID:weakSelf.selItem.productId productUpdateTime:ServerTimestamp frontPage:@"充值界面"];
        
    }];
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
            
            //刷新列表数据
            [self setDataIsCheck:NO completeBlk:nil];
        }];
    }else{
        // 支付宝
        if(!model.alipayResult || model.alipayResult.length == 0){
            MWToast.show(@"获取支付宝参数错误");
            return;
        }
        
        if ([model.alipayResult hasPrefix:@"https"] || [model.alipayResult hasPrefix:@"http"]) {
            [MWSystemTool openURL:model.alipayResult completion:^(BOOL success) {

                if(success){
                    
                }
                //刷新列表数据
                [self setDataIsCheck:NO completeBlk:nil];

            }];
        }else{
            [QX9_GCAlipayManager_MY7 addAlipayWithInfo:model.alipayResult];
        }
    }
}



- (void)postQxAddOrder:(NSString *)orderNo
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionary];
    dict[@"username"] = @(MWCache.user.userId).stringValue;
    dict[@"pay_type"] = @"21";
    dict[@"role_id"] = @(MWCache.user.userId).stringValue;
    dict[@"role_name"] = MWCache.user.nickname ?: @"";
    
    dict[@"cp_trade_sn"] = orderNo ?: @"";
    dict[@"commodity_id"] = @(self.selItem.productId).stringValue ?: @"";
    dict[@"commodity"] = self.selItem.iapProductId ?: @"";
    dict[@"money"] = @(self.selItem.price);
    QX_SDK_ORDER(dict);
}


- (void)switchPayWay:(UIButton *)btn
{
    NSInteger index = btn.tag - 999 +1;
    self.currentPayIndex = index;
    [self configPayStyle];
}

#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.model.products.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.model.products.count) {
        return UITableViewCell.new;
    }
    QX9_GCRechargeTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCRechargeTableViewCell_MY7.class) forIndexPath:indexPath];
    GCRechargeItemModel *item = self.model.products[indexPath.row];
    [cell reloadCellWithModel:item];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.model.products.count) return;
    self.selItem = self.model.products[indexPath.row];
    NSString *tagName = @"";
    if (self.selItem.isFirst && self.selItem.firstExtGive) {
        tagName = @"首充特惠";
    } else {
        tagName = self.selItem.extFlag.length ? tagName : @"";
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 74.f;
}

#pragma mark - Set

- (void)setSelItem:(GCRechargeItemModel *)selItem {
    _selItem.isSelected = NO;
    _selItem = selItem;
    _selItem.isSelected = YES;
}

#pragma mark - Getting

- (UIView *)payView
{
    UIView *view = UIView.new;
    view.backgroundColor = UIColor.clearColor;
    
    UILabel *titleLabel = UILabel.new;
    titleLabel.font = GCFont(12);
    titleLabel.textColor = [UIColor colorWithHexString:@"#1B1B1B"];
    titleLabel.text = @"支付方式";
    [view addSubview:titleLabel];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.left.offset(12);
        make.height.equalTo(@(12));
    }];
    
    
    NSArray *titles = @[@"微信",@"支付宝"];
    
    CGFloat btnWidth = 120;
    CGFloat btnHeight = 40;
    
    for (NSInteger i = 0; i<titles.count; i++) {
        UIButton *btn = UIButton.new;
        btn.tag = 999 + i;
        btn.titleLabel.font = GCFont(16);
        [btn setTitle:titles[i] forState:UIControlStateNormal];
        [btn addTarget:self action:@selector(switchPayWay:) forControlEvents:UIControlEventTouchUpInside];
        [view addSubview:btn];
        btn.layer.cornerRadius = 6.0f;
        CGFloat btnOffsetX = btnWidth*i + i*20;
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(titleLabel.mas_bottom).offset(10);
            make.left.equalTo(titleLabel.mas_left).offset(btnOffsetX);
            make.width.equalTo(@(btnWidth));
            make.height.equalTo(@(btnHeight));
        }];
        btn.backgroundColor = [UIColor whiteColor];
        if(i == 0){
            [btn setImage:[GCMineModuleService imageNamed:@"icon_wechat"] forState:UIControlStateNormal];
        }else{
            [btn setImage:[GCMineModuleService imageNamed:@"icon_alipay"] forState:UIControlStateNormal];
        }
        [btn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:2];
        [self.payBtns addObject:btn];
    }
    
    if(self.payBtns.count >0){
        self.currentPayIndex = 1;
        [self configPayStyle];
    }
    return view;
}

- (void)configPayStyle
{
    if(self.payBtns.count <= 0) return;
    if(self.currentPayIndex <= 0) return;
    
    for (UIButton *btn in self.payBtns) {
        //btn.backgroundColor = [UIColor colorWithHexString:@"#F5F6FA"];
        btn.layer.borderWidth = 0;
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    }
    NSInteger index = self.currentPayIndex - 1;
    UIButton *cBtn = self.payBtns[index];
   
    cBtn.layer.borderWidth = 1.0f;
    cBtn.layer.borderColor = GCColor_Main.CGColor;
    [cBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
}


- (UIView *)footerView {
    if (!_footerView) {
        _footerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 126+SafeArea_H)];
        _footerView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        
        UIView *payView = [self payView];
        [_footerView addSubview:payView];
        CGFloat payViewHeight = 60;
        [payView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(15);
            make.left.offset(0);
            make.right.offset(0);
            make.height.mas_equalTo(payViewHeight);
        }];
        
        
        
        UIButton *payBtn = [UIButton new];
        [payBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [payBtn setTitle:@"立即充值" forState:UIControlStateNormal];
        [payBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [payBtn addTarget:self action:@selector(payAction) forControlEvents:UIControlEventTouchUpInside];
        payBtn.titleLabel.font = GCFont_Regular(16);
        payBtn.layer.cornerRadius = 6;
        payBtn.clipsToBounds = YES;
        [_footerView addSubview:payBtn];
        [payBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(payView.mas_bottom).offset(30);
            make.left.offset(16);
            make.right.offset(-16);
            //make.top.offset(26);
            make.height.mas_equalTo(50);
        }];
        
        QX9_GCLinkLabel_MY7 *desLab = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(10) linkFont:GCFont_Regular(10) textColor:GCColor_Text4 textLinkColor:GCColor_Text1];
        NSDictionary *infoDict =[[NSBundle mainBundle] infoDictionary];
        NSString *appName =[infoDict objectForKey:@"CFBundleDisplayName"];
        NSString *linkStr =  [NSString stringWithFormat:@"《%@支付协议》",appName];
        NSString *desStr =  [NSString stringWithFormat:@"支付既表示同意%@",linkStr];
        WeakSelf(self);
        [desLab setText:desStr linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
            //协议点击
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeRechagePolicy]];
            [weakself.navigationController pushViewController:vc animated:YES];
            
        }];
        
        [_footerView addSubview:desLab];
        [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(payBtn.mas_bottom).offset(10);
            make.centerX.offset(0);
        }];
    }
    return _footerView;
}

- (QX9_GCRechargeTableHeaderView_MY7 *)headerView {
    if (!_headerView) {
        _headerView = [[QX9_GCRechargeTableHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 45)];
    }
    return _headerView;
}

@end
