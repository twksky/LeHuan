//
//  QX9_GCFirstChargeAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/6/26.
//

#import "QX9_GCFirstChargeAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/AttributedStringCommon.h>
#import "UIView+SDCorner.h"
#import "UIView+Gradient.h"
#import "QX9_GCFirstRechargeCell_MY7.h"
#import <GCPublic/GCRechargeModel.h>
#import <GCPublic/GCApi+Mine.h>
#import "MWCache+MemoryAndDisk.h"
#import <GCPublic/GCApi+Home.h>
#import "GCRechargeOrderPreModel.h"
#import <GCPublic/QX9_GCIAPManager_MY7.h>
#import <QxReportSDK/QXPublic.h>
#import "UIButton+Extension.h"
#import <MWThirdShare/MWShareAuthManager.h>
#import "MWSystemTool.h"
#import "QX9_GCAlipayManager_MY7.h"

@interface QX9_GCFirstChargeAlertView_MY7 ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UIImageView *topBgImg;

@property (nonatomic, strong)UILabel *priceLablel;
@property (nonatomic, strong)UIView *productsView;

@property (nonatomic, strong)UITableView *tableView;

/// 充值数据
@property (nonatomic, strong) GCRechargeModel * model;

/// 选中的
@property (nonatomic, strong) GCRechargeItemModel * selItem;

//@property (nonatomic, strong) MWToast *mwtost;

// 当前支付方式 0，没有选择 1：微信 2: 支付宝
@property (nonatomic, assign) NSInteger  currentPayIndex;


@end

@implementation QX9_GCFirstChargeAlertView_MY7


- (void)dealloc
{
    GCLog(@"-------------QX9_GCFirstChargeAlertView release--------");
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (instancetype)init {
    if (self = [super init]) {
        self.backgroundColor = [UIColor clearColor];
        //[self setupUIData];
        [self setupView];
        [self addNotification];
    }
    return self;
}


- (void)setupView
{
    CGFloat topBgRateW = 0.64;
    CGFloat topBgHeight = topBgRateW*Screen_W;
    CGFloat topBgRateH = 0.60;
    
    CGFloat containerVY = topBgHeight*topBgRateH;
    
    [self addSubview:self.container];
    [self addSubview:self.topBgImg];
    CGFloat containerH = Screen_H*0.66;
    
    self.container.frame = CGRectMake(0, containerVY, Screen_W, containerH);
    self.topBgImg.frame =  CGRectMake(0, 0, Screen_W, topBgHeight);
    
    CGRect frame = self.frame;
    frame.size.width = Screen_W;
    frame.size.height = CGRectGetMaxY(self.container.frame);
    self.frame = frame;
    
    CGFloat bottomH = 100 + SafeArea_H;
    
    CGFloat productViewY = topBgHeight*0.9;
    
    
//    UIView *productsView = UIView.new;
//    productsView.backgroundColor = UIColor.whiteColor;
//    self.productsView = productsView;
    
    [self.container addSubview:self.productsView];
    self.productsView.frame = CGRectMake(20, productViewY-containerVY, Screen_W-20*2, self.frame.size.height-bottomH-productViewY);
    [self.productsView viewTopCornerRadius:10 borderColor:nil];
    
    
    [self configRechargeListView:self.productsView];
    

    
    UIView *bottomView = UIView.new;
    bottomView.backgroundColor = [UIColor colorWithHexString:@"#e37c35"];
    [self.container addSubview:bottomView];

    [bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.container.mas_bottom);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(bottomH));
    }];
    
    
    [self configBottomView:bottomView];
    
    [self updatePriceLabel:@"0"];

}


- (void)configRechargeListView:(UIView *)configView
{
    //GCLog(@"configProductView");
    UIImageView *bgImgView = UIImageView.new;
    bgImgView.userInteractionEnabled = YES;
    bgImgView.image = [GCMineModuleService imageNamed:@"vip_fc_bg"];
    bgImgView.contentMode = UIViewContentModeScaleAspectFit;
    [configView addSubview:bgImgView];
    

   // bgImgView.layer.
    [bgImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(configView.mas_top).offset(10);
        make.left.equalTo(configView.mas_left).offset(16);
        make.right.equalTo(configView.mas_right).offset(-16);
        make.height.equalTo(@(60));
    }];
    
    
    UIImageView *topLeftImg = UIImageView.new;
    topLeftImg.image = [GCMineModuleService imageNamed:@"mine_vip_tips"];
    [bgImgView addSubview:topLeftImg];
    
    UILabel *label = UILabel.new;
    label.text = @"聊天5折、视频8折等8项权限";
    label.font = GCFont(10);
    label.textColor = [UIColor colorWithHexString:@"ab9c94"];
    [bgImgView addSubview:label];
    
    CGFloat imgRate = 8.3;
    CGFloat imgH = 20;
    CGFloat imgW = imgRate * imgH;
    [topLeftImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(bgImgView.mas_centerY).offset(-2);
        make.left.equalTo(bgImgView.mas_left).offset(20);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgW));
    }];
    
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgImgView.mas_centerY).offset(2);
        make.left.equalTo(bgImgView.mas_left).offset(20);
        make.height.equalTo(@(15));
    }];
    
    UIButton *openBtn = UIButton.new;
    [openBtn setupGradientViewLeftRightWithColors:@[[UIColor colorWithHexString:@"fef0e5"],[UIColor colorWithHexString:@"ffe0cc"]]];
    openBtn.titleLabel.font = GCFont_Bold(14);
    [openBtn setTitleColor:[UIColor colorWithHexString:@"342118"] forState:UIControlStateNormal];
    [openBtn setTitle:@"立即开通" forState:UIControlStateNormal];
    [openBtn addTarget:self action:@selector(openNobleAction) forControlEvents:UIControlEventTouchUpInside];
    openBtn.layer.cornerRadius = 35/2.0f;
    [bgImgView addSubview:openBtn];
    [openBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(bgImgView.mas_centerY);
        make.right.equalTo(bgImgView.mas_right).offset(-20);
        make.height.equalTo(@(35));
        make.width.equalTo(@(80));
    }];
    
    [configView addSubview:self.tableView];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgImgView.mas_bottom).offset(0);
        make.left.equalTo(configView.mas_left);
        make.right.equalTo(configView.mas_right);
        make.bottom.equalTo(configView.mas_bottom);
    }];
    
}

- (void)configBottomView:(UIView *)bottomView
{
    UILabel *priceLabel = UILabel.new;
    [bottomView addSubview:priceLabel];
    self.priceLablel = priceLabel;
    [priceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bottomView.mas_top).offset(0);
        make.left.equalTo(bottomView.mas_left).offset(20);
        make.right.equalTo(bottomView.mas_right);
        make.height.equalTo(@(40));
    }];
    
    /*
    UIButton *payBtn = UIButton.new;
    [bottomView addSubview:payBtn];
    payBtn.backgroundColor = UIColor.whiteColor;
    payBtn.layer.cornerRadius = 5.0f;
    [payBtn setTitle:@"立即支付" forState:UIControlStateNormal];
    payBtn.titleLabel.font = GCFont_Regular(16);
    [payBtn setTitleColor:bottomView.backgroundColor forState:UIControlStateNormal];
    [payBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(priceLabel.mas_bottom).offset(15);
        make.centerX.equalTo(bottomView.mas_centerX);
        make.height.equalTo(@(44));
        make.width.equalTo(@(130));
    }];
    [payBtn addTarget:self action:@selector(payActions) forControlEvents:UIControlEventTouchUpInside];*/
   
   
    NSArray *titles = @[@"微信支付",@"支付宝支付"];
    for (NSInteger i = 0; i<titles.count; i++) {
        UIButton *btn = [UIButton new];
        [bottomView addSubview:btn];
        btn.tag = 100 +i;
        btn.backgroundColor = [UIColor whiteColor];
        btn.layer.cornerRadius = 6.0f;
        btn.titleLabel.font = GCFont(14);
        [btn setTitle:titles[i] forState:UIControlStateNormal];
        [btn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:5];
        [btn addTarget:self action:@selector(commonPayActions:) forControlEvents:UIControlEventTouchUpInside];
        
        if(i == 0){
            [btn setImage:[GCMineModuleService imageNamed:@"icon_wechat"] forState:UIControlStateNormal];
            [btn setTitleColor:[UIColor colorWithHexString:@"5ac33a"] forState:UIControlStateNormal];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(priceLabel.mas_bottom).offset(15);
                make.left.equalTo(bottomView.mas_left).offset(20);
                make.right.equalTo(bottomView.mas_centerX).offset(-15);
                make.height.equalTo(@(44));
            }];
        }else{
            // 71 167 234
            [btn setImage:[GCMineModuleService imageNamed:@"icon_alipay"] forState:UIControlStateNormal];
            [btn setTitleColor:[UIColor colorWithHexString:@"47a7ea"] forState:UIControlStateNormal];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(priceLabel.mas_bottom).offset(15);
                make.left.equalTo(bottomView.mas_centerX).offset(15);
                make.right.equalTo(bottomView.mas_right).offset(-20);
                make.height.equalTo(@(44));
            }];
        }
       
        
    }
    
   
    
    
    
    
}

- (void)updatePriceLabel:(NSString *)price
{
    NSMutableAttributedString *as = [AttributedStringCommon commonTextAttrString:@"应付 " font:GCFont_Regular(16) textColor:UIColor.whiteColor scale:NO];
    
   // NSString *price = @"6";
    
    NSMutableAttributedString *as1 = [AttributedStringCommon commonTextAttrString:[NSString stringWithFormat:@"¥%@",price] font:GCFont_Bold(30) textColor:UIColor.whiteColor scale:NO];
    
    [as appendAttributedString:as1];
    self.priceLablel.attributedText = as;
}


#pragma mark - notification


- (void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(rechargeSuccessNotification:) name:GCNotification_MessageRechrgeSuccess object:nil];
}

- (void)rechargeSuccessNotification:(NSNotification *)note
{
    [self showPaySuccessAlert];
}


#pragma mark - Set

- (void)setSelItem:(GCRechargeItemModel *)selItem {
    _selItem.isSelected = NO;
    _selItem = selItem;
    _selItem.isSelected = YES;
}

- (void)reloadAlertView:(GCRechargeModel *)model
{
    
    if(model){
        _model = model;
        [self reloadView];
    }else{
        [self getFirstRechargeInfo];
    }
   
    
}


- (void)reloadView{
    if (self.model.products.count) {
        self.selItem = [self.model.products firstObject];
        NSString * price = [NSString gc_64moneyStringWithPrice:self.selItem.price];
        [self updatePriceLabel:price];
    }
    [self.tableView reloadData];
}

#pragma mark - actions

- (void)openNobleAction
{
   
    if(self.openVipHandler){
        self.openVipHandler();
    }else{
        UIViewController *vc = [GCMineModuleService getNobleViewControllerWithNobleId:0 isSendMode:NO targetUserId:MWCache.user.userId];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        if(self.hideBlock){
            self.hideBlock(GCFirstReChargeHideTypeByOpenVip);
        }
        
        [MWAlerter hideAlerterId:GCAlerterId_FirstRechargeAlert];
    }
    
    
}

- (void)payActions
{
    
    WeakSelf(self)
    [self checkRechargeWithCompletion:^(BOOL success) {
        if(!success){
            MWToast.showMsg(@"充值已失效，请重试");
            return;;
        }
       // weakself.mwtost = MWToast.superView(self.superview).showHud();
        //weakSelf.mwtost = MWToast.duration(0).showHud();

//        [UIView showLoading];
        MWToast.duration(0.1).showHud();
        
        [[[weakself.api makeDataClass:[GCRechargeOrderPreModel class]] makeCompletionHandler:^(MWResponseModel *response) {
            if(!response.isSuccess){
                MWToast.show(response.msg);
               // [weakself.mwtost hide];
                [MWToast clear];
                return;
            }
            GCRechargeOrderPreModel * model = response.data;
            [weakself postQxAddOrder:model.orderNo];
            
           // if(!weakself.mwtost) weakself.mwtost =  MWToast.showHud();
           
                    
            [[QX9_GCIAPManager_MY7 defaultManager] buyWithType:GCIAPProductType_Gold orderID:model.orderNo productID:weakself.selItem.iapProductId respone:^(BOOL isSuccess, GCIAPManagerModel *respModel, NSError *error, GCCheckServiceCallBack callback) {
                GCLog(@" ---- buy ----  %@",isSuccess ? @"success" : error.description);
                
                
                // StrongSelf(weakself);
                if (!isSuccess) {
                    if(callback) callback(NO);
                    //[weakself.mwtost hide];
                    [MWToast clear];
                    (error.code == 2) ?  MWToast.showMsg(@"用户取消支付") : MWToast.showMsg(@"支付失败");
                    return;
                }
                
                //if(!weakself.mwtost) weakself.mwtost = MWToast.showHud();
                
                //支付校验
                [[weakself.api  makeCompletionHandler:^(MWResponseModel *responseCheck) {
                        
                   // [weakself.mwtost hide];
                    [MWToast clear];
                    
                    if (!responseCheck.isSuccess) {
                        
                        if(callback) callback(response.code == GCResponseCodeFailedIAPServiceCheck);
                        
                        [MWAlerter alertPaySuccess:NO title:@"没有查询到支付结果" des:responseCheck.msg closeAction:^{
                            
                        }];
                        return;
                    }
                    
                    if (callback) callback(YES);
                
                    
                    //成功
                    [weakself showPaySuccessAlert];
                    
                    
                }] iapVerWithReceiptData:respModel.receiptString orderNo:respModel.orderId transactionID:respModel.transactionID];
            }];
                    
        }]getRechargeOrderInfoWithMethod:GCRechargeMethodTypeIap productID:weakself.selItem.productId productUpdateTime:ServerTimestamp frontPage:@"首页充值"] ;
    }];
}



- (void)showPaySuccessAlert
{
    //成功
    NSString * msg = [self.selItem getSuccessMsg];
    [MWAlerter alertPaySuccess:YES title:@"支付成功" des:msg closeAction:^{
        
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RechargeSuccess object:@{@"type":@(GCRechargeUITypeFirstAlert)}];
    }];
    
    [MWAlerter hideAlerterId:GCAlerterId_FirstRechargeAlert];
}


- (void)commonPayActions:(UIButton *)button
{
    if(GCSupportPay != 1){
        MWToast.show(@"暂时不支持支付");
        return;
    }
    
    NSInteger index = button.tag - 100;
    
    self.currentPayIndex = index + 1;
    
    GCRechargeMethodType methodType = (self.currentPayIndex == 1) ? GCRechargeMethodTypeWX :GCRechargeMethodTypeAli;
    
    WeakSelf(self)
    [self checkRechargeWithCompletion:^(BOOL success) {
        if(!success){
            MWToast.showMsg(@"充值已失效，请重试");
            return;;
        }
       // weakself.mwtost = MWToast.superView(self.superview).showHud();
        //weakSelf.mwtost = MWToast.duration(0).showHud();

//        [UIView showLoading];
        MWToast.duration(0.1).showHud();
        
        [[[weakself.api makeDataClass:[GCRechargeOrderPreModel class]] makeCompletionHandler:^(MWResponseModel *response) {
            [MWToast clear];
            if(!response.isSuccess){
                MWToast.show(response.msg);
               // [weakself.mwtost hide];
                return;
            }
            GCRechargeOrderPreModel * model = response.data;
            [weakself postQxAddOrder:model.orderNo];
            
            [weakself pushToWXOrZfb:model];
            
           // if(!weakself.mwtost) weakself.mwtost =  MWToast.showHud();

                    
        }]getRechargeOrderInfoWithMethod:methodType productID:weakself.selItem.productId productUpdateTime:ServerTimestamp frontPage:@"首页充值"] ;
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



#pragma mark - getter

- (UIView *)container
{
    if(!_container){
        _container = [[UIView alloc] init];
        _container.backgroundColor = [UIColor colorWithHexString:@"#e0a57b"];
    }
    return _container;
}

- (UIImageView *)topBgImg
{
    if(!_topBgImg){
        _topBgImg = UIImageView.new;
        _topBgImg.userInteractionEnabled = YES;
        _topBgImg.image = [GCMineModuleService imageNamed:@"vip_fc_gift"];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
        [_topBgImg addGestureRecognizer:tap];
    }
    return _topBgImg;
}

- (UIView *)productsView
{
    if(!_productsView){
        _productsView = UIView.new;
        //_productsView.backgroundColor = UIColor.whiteColor;
        _productsView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    }
    return _productsView;
}


- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorColor = [UIColor clearColor];
        _tableView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [UIView new];
        [_tableView registerClass:[QX9_GCFirstRechargeCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCFirstRechargeCell_MY7.class)];
    
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
    }
    return _tableView;
}


#pragma mark - tableview

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.model.products.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCFirstRechargeCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCFirstRechargeCell_MY7.class) forIndexPath:indexPath];
    GCRechargeItemModel *item = self.model.products[indexPath.row];
    [cell reloadCellWithModel:item];
    return cell;
}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 74.f;
}


- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.model.products.count) return;
    self.selItem = self.model.products[indexPath.row];
    
    NSString * price = [NSString gc_64moneyStringWithPrice:self.selItem.price];
    [self updatePriceLabel:price];
    
}

- (void)disMiss
{
    if(self.hideBlock){
        self.hideBlock(GCFirstReChargeHideTypeByClickOutSide);
    }
    
    [MWAlerter hideAlerterId:GCAlerterId_FirstRechargeAlert];
}

#pragma mark - 获取充值数据
- (void)getFirstRechargeInfo
{
    WeakSelf(self)
    [self.api getFirstRechargeInfo:^(MWResponseModel *response) {
        StrongSelf(self)
        
        if(!response.isSuccess) return;
        self.model = (GCRechargeModel *)response.data;
        [self reloadView];
    }];
}



- (void)checkRechargeWithCompletion:(void(^)(BOOL success))completeBlk
{
    
    WeakSelf(self);
    [self.api getFirstRechargeInfo:^(MWResponseModel *response) {
        StrongSelf(self)
        if(!response.isSuccess){
            !completeBlk?:completeBlk(NO);
            return;
        }
        GCRechargeModel * model = response.data;
        
        // 验证数据是否还存在
        if(self.selItem && model.products.count){
            NSPredicate * pre = [NSPredicate predicateWithFormat:@"productId=%d",self.selItem.productId];
            NSArray * arr = [model.products filteredArrayUsingPredicate:pre];
            if(arr.count){
                !completeBlk?:completeBlk(YES);
            }else{
                !completeBlk?:completeBlk(NO);
            }
        }else{
            !completeBlk?:completeBlk(NO);
        }
        
    }];
    
}

- (void)getRechageInfo
{
    //获取充值类型数据
    WeakSelf(self);
    [[[self.api makeDataClass:GCRechargeModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if(response.isSuccess){
            GCRechargeModel * model = response.data;
            self.model = model;
        }
        [self.tableView reloadData];
    }] getRechargeInfo] ;
}

@end



