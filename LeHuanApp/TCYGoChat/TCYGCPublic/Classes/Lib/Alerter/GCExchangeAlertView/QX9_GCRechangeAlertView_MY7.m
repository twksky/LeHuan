//
//  GCRechangeAlertView.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/28.
//

#import "QX9_GCRechangeAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>

#import "QX9_GCRechangeAlertItemView_MY7.h"
#import <GCPublic/GCDataSource.h>

#import "GCRechargeOrderPreModel.h"
#import <GCPublic/QX9_GCIAPManager_MY7.h>
#import <QxReportSDK/QXPublic.h>
#import <MWThirdShare/MWShareAuthManager.h>
#import "MWSystemTool.h"
#import "QX9_GCAlipayManager_MY7.h"

@interface QX9_GCRechangeAlertView_MY7 ()

/// 背景
@property (nonatomic, strong) UIImageView * bgV;

/// 标题
@property (nonatomic, strong) UILabel * titleLab;

/// 描述
@property (nonatomic, strong) UILabel * desLab;

/// 关闭按钮
@property (nonatomic, strong) UIButton * closeBtn;

/// 支付项view
@property (nonatomic, strong) NSMutableArray <QX9_GCRechangeAlertItemView_MY7 *> * itemViewsArr;

/// 去获取
@property (nonatomic, strong) UIButton * goGainBtn;

/// 充值数据
@property (nonatomic, strong) GCRechargeModel * model;

/// 支付按钮
@property (nonatomic, strong) UIButton * payBtn;
/// 选中的
@property (nonatomic, strong) GCRechargeItemModel * selItem;

@property (nonatomic, strong) UIScrollView *containerScrollView;

//@property (nonatomic, strong) MWToast *mwtost;

// 当前支付方式 0，没有选择 1：微信 2: 支付宝
@property (nonatomic, assign) NSInteger  currentPayIndex;


/// 标题
@property (nonatomic, copy) NSString * titleStr;

/// 描述
@property (nonatomic, copy) NSString * desStr;

/// 前项页面
@property (nonatomic, copy) NSString * frontPage;

///是否非氪（总）金币余额不足
@property (nonatomic, assign) BOOL isFake;

@property (nonatomic, strong) NSMutableArray *payBtnLists;

@end

@implementation QX9_GCRechangeAlertView_MY7


- (void)dealloc
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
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

#pragma mark- 获取数据
/// 获取充值数据
/// @param blk 回调
+ (void)getRechangeProductsWithBlk:(void(^)(GCRechargeModel * model, BOOL success))blk {

    //获取充值类型数据
    [[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeDataClass:[GCRechargeModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCRechargeModel * model = response.data;
            !blk?:blk(model,YES);
        } else {
            !blk?:blk(nil,NO);
        }

    }] getRechargeInfo];
    
    
}


#pragma mark- init
/// 初始化
/// @param title 标题
/// @param des 描述
/// @param products 商品列表
/// @param isFake 是否非氪
- (instancetype)initWithTitle:(NSString *)title
                          des:(NSString *)des
                     products:(GCRechargeModel *)products
                    frontPage:(NSString *)frontPage
                       isFake:(BOOL)isFake {
    if (self = [super init]) {
        self.titleStr = title;
        self.desStr = des;
        self.model = products;
        self.frontPage = frontPage;
        self.isFake = isFake;
        
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    
    [self addNotification];
    
    self.userInteractionEnabled = YES;
    //view add
    [self addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    self.bgV.layer.cornerRadius = 16;
    self.bgV.clipsToBounds = YES;
    
    [self.bgV addSubview:self.closeBtn];
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(20);
        make.right.offset(-20);
        make.width.height.mas_equalTo(26);
    }];
    
    [self.bgV addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(24);
        make.top.offset(20);
        make.height.mas_equalTo(22);
        make.right.lessThanOrEqualTo(self.closeBtn.mas_left).offset(-10);
    }];
    
    [self.bgV addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab);
        make.top.equalTo(self.titleLab.mas_bottom).offset(5);
        make.right.lessThanOrEqualTo(self).offset(-20);
    }];
    
    self.titleLab.text = self.titleStr;
    self.desLab.text = self.desStr;
    [self.bgV addSubview:self.containerScrollView];
    
    [self layoutIfNeeded];
    
    NSInteger numOfLine = 3; //一行多少个
    CGFloat leftSpace = 20;
    CGFloat betweenXSpace = 12;
    CGFloat btnW = floor(Screen_W - betweenXSpace*(numOfLine - 1) - 2*leftSpace)/numOfLine;
    CGFloat btnH = 93;
    CGFloat betweenYSpace = 10;
    NSArray * dataArr = self.model.products;
    
    CGFloat scrollContentH = 0;
    
    UIView * lastView = nil;
    for (int i = 0 ;i < dataArr.count; i ++) {
        //行
        int rowNum = i/numOfLine;//((i+1)%numOfLine == 0 && (i+1)/numOfLine != 0)?i/numOfLine:i/numOfLine+1;
        //列
        int lineNum = i%numOfLine;
        
        GCRechargeItemModel * item = dataArr[i];
        
        QX9_GCRechangeAlertItemView_MY7 * itemBtn = [[QX9_GCRechangeAlertItemView_MY7 alloc] initWithFrame:CGRectMake(0, 0, btnW, btnH)];
        [itemBtn setItemData:item];
        itemBtn.tag = i + 1000;
        [itemBtn addTarget:self action:@selector(itemBtnAction:) forControlEvents:UIControlEventTouchUpInside];
       // [self.bgV addSubview:itemBtn];
        [self.containerScrollView addSubview:itemBtn];
        
        [itemBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            //x
            make.left.offset((btnW + betweenXSpace)*lineNum + leftSpace);
            
            //y
           // make.top.equalTo(self.desLab.mas_bottom).offset((btnH + betweenYSpace)*rowNum + 16);
            make.top.equalTo(self.containerScrollView.mas_top).offset((btnH + betweenYSpace)*rowNum + 16);
            
            make.height.mas_equalTo(btnH);
            make.width.mas_equalTo(btnW);
           
        }];
        
        [self.itemViewsArr addObject:itemBtn];
        if (i == dataArr.count - 1) {
           // lastView = itemBtn;
            scrollContentH = (btnH + betweenYSpace)*(rowNum + 1) + 16;
        }
    }

    CGFloat scrollH =  MIN(scrollContentH, Screen_H/2.0f);
    
    [self.containerScrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.desLab.mas_bottom);
        make.left.right.offset(0);
        make.height.equalTo(@(scrollH));
    }];
    
    [self.containerScrollView setContentSize:CGSizeMake(Screen_W, scrollContentH+50)];
    
    lastView = self.containerScrollView;
    
    UIView *payView = [self paySelectView];
    [self.bgV addSubview:payView];
    
    CGFloat payViewHeight = 70;
    [payView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(lastView.mas_bottom).offset(20);
        make.left.offset(0);
        make.right.offset(0);
        make.height.mas_equalTo(payViewHeight);
    }];
    
    [self addSubview:self.goGainBtn];
    [self addSubview:self.payBtn];

    [self.goGainBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        /*
        if (lastView) {
            make.top.equalTo(lastView.mas_bottom).offset(20);
        } else {
            make.top.equalTo(self.desLab.mas_bottom).offset(20);
        }*/
        make.top.equalTo(payView.mas_bottom).offset(30);
        make.left.offset(20);
        make.right.equalTo(self.payBtn.mas_left).offset(-12);
        make.height.mas_equalTo(50);
        make.bottom.offset(-10 - SafeArea_H);
    }];
    
    [self.payBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.goGainBtn);
        if (self.isFake) {
            make.left.equalTo(self.mas_centerX).offset(6);
        } else {
            make.left.offset(20);
        }
        make.right.offset(-20);
        make.height.mas_equalTo(50);
        make.bottom.equalTo(self.goGainBtn);
    }];
    
    self.goGainBtn.hidden = !self.isFake;
    

    
    //设置默认选中项
    [self itemBtnDefaultSel:0];
    
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
}

#pragma mark- Event

/// 按钮默认选中项
/// @param index 索引
- (void)itemBtnDefaultSel:(NSInteger)index {
    QX9_GCRechangeAlertItemView_MY7 * currSelBtn = [self viewWithTag:index + 1000];
    if (currSelBtn) {
        [self itemBtnAction:currSelBtn];
    }
}

/// 选中
/// @param sender 按钮
- (void)itemBtnAction:(QX9_GCRechangeAlertItemView_MY7 *)sender {
    [self.itemViewsArr enumerateObjectsUsingBlock:^(QX9_GCRechangeAlertItemView_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [obj setSelected:NO];
    }];
    [sender setSelected:YES];
    self.selItem = self.model.products[sender.tag - 1000];
}
/// 确认支付
/// @param sender 按钮
- (void)payOldAction:(UIButton *)sender {
    
    
    if (self.selItem) {
//        !self.closeBlk?:self.closeBlk();
        WeakSelf(self);
       // self.mwtost = MWToast.superView(self.superview).showHud();
        
       // [QX9_GCRechangeAlertView_MY7 showLoadingView];
        MWToast.duration(0.1).showHud();
        
        [[[GCApi.new  makeDataClass:[GCRechargeOrderPreModel class]] makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            if (response.isSuccess) {
                GCRechargeOrderPreModel * model = response.data;
                
                //支付过程成功 还未走服务端验证， 下次启动会走 GCModuleProxy + (BOOL)paySuccessToCheckFromService:(GCIAPManagerModel *)model
                [weakself postQxAddOrder:model.orderNo];
               // GCLog(@"order mwtost:%@",weakself.mwtost);
                
                [[QX9_GCIAPManager_MY7 defaultManager] buyWithType:GCIAPProductType_Gold orderID:model.orderNo productID:self.selItem.iapProductId respone:^(BOOL isSuccess, GCIAPManagerModel *respModel, NSError *error, GCCheckServiceCallBack callback) {
                    GCLog(@" ---- buy ----  %@",isSuccess ? @"success" : error.description);
                    
                   // GCLog(@"buyWithType mwtost:%@",weakself.mwtost);
                    StrongSelf(self);
                    if (isSuccess) {
                        //支付校验
                        [[self.api makeCompletionHandler:^(MWResponseModel *responseCheck) {
                            
                           // GCLog(@"iapVer mwtost:%@",weakself.mwtost);
                            
                            if (responseCheck.code == GCResponseCodeSuccess || responseCheck.code == GCResponseCodeFailedIAPServiceCheck) {
                                if (callback) {
                                    callback(YES);
                                }
                            }
                            if (responseCheck.isSuccess) {
                                //成功
                                [self showPaySuccessAlert];
    
                            } else {

                                !self.payReusltBlk?:self.payReusltBlk(NO,responseCheck.msg);
                            }
                             
                           // [self.mwtost hide];
                            [MWToast clear];
                            
                        }] iapVerWithReceiptData:respModel.receiptString orderNo:respModel.orderId transactionID:respModel.transactionID];
                        
                    } else {
                        if (callback) {
                            callback(NO);
                        }
                        //[self.mwtost hide];
                        [MWToast clear];
//                        MWToast.show(error.userInfo[@"NSLocalizedDescription"]);
                
                        !self.payReusltBlk?:self.payReusltBlk(NO,(error.code == 2)?@"用户取消支付":@"支付失败");
                    }
                }];
                
                
                
            } else {
               // MWToast.show(response.msg);
                [MWToast clear];
               
            }
            
        }] getRechargeOrderInfoWithMethod:GCRechargeMethodTypeIap productID:self.selItem.productId productUpdateTime:ServerTimestamp frontPage:@"余额不足弹窗"/*self.frontPage*/];
        
    }
    else {
        MWToast.showMsg(@"请选择充值金额");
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

/// 去获得
/// @param sender 按钮
- (void)goGainAction:(UIButton *)sender {
    //去任务中心
    UIViewController * viewController = [GCMineModuleService getTaskViewController];
    [GCRtcModuleService animateCallVcToFloatView];
    if ([GoChat currentVc].presentingViewController && [GoChat currentVc].beingDismissed) {
        UIViewController *pushVc = [GoChat currentVc].presentingViewController;
        if ([pushVc isKindOfClass:UITabBarController.class]) {
            pushVc = [(UITabBarController *)pushVc selectedViewController];
        }
        if (![pushVc isKindOfClass:UINavigationController.class]) {
            pushVc = pushVc.navigationController;
        }
        // 如果正在通话控制器，需要收起通话页面再push
        [(UINavigationController *)pushVc pushViewController:viewController animated:YES];
    } else {
        // 不在通话控制器，直接跳
        [[GoChat currentVc].navigationController pushViewController:viewController animated:YES];
    }

    
    
    !self.closeBlk?:self.closeBlk();
}



- (void)showPaySuccessAlert
{
    NSString * msg = [self.selItem getSuccessMsg];
    [MWAlerter hideAlerterId:GCAlerterId_BalanceNotEnough];
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"支付成功" msg:msg leftTitle:nil leftAction:nil rightTitle:self.closeBtnTitle ?: @"我知道了" rightAction:^(MWAlerter *alerter) {
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RechargeSuccess object:@{@"type":@(GCRechargeUITypeAlert)}];
        
        !self.payReusltBlk?:self.payReusltBlk(YES,@"");
    } hideWhenTouchOutside:NO];
    maker.style.image = [GCModuleService imageNamed:@"paySuccess"];
    maker.style.dismissBtnStyle = MWAlerterDismissBtnStyleRightTop;
    maker.superView = GoChat.window;
    [MWAlerter alertMaker:maker];
}

- (void)payAction:(UIButton *)sender {
    
    if(GCSupportPay != 1){
        MWToast.show(@"暂时不支持支付");
        return;
    }
    
    if(!self.selItem){
        MWToast.showMsg(@"请选择充值金额");
        return;
    }
    
    
    GCRechargeMethodType methodType = (self.currentPayIndex == 1) ? GCRechargeMethodTypeWX :GCRechargeMethodTypeAli;
    
    WeakSelf(self);
//    [UIView showLoading];
    MWToast.duration(0.1).showHud();
            
    [[[GCApi.new  makeDataClass:[GCRechargeOrderPreModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        
        [MWToast clear];
        
        if(response.isSuccess){
            GCRechargeOrderPreModel * model = response.data;
            [weakself postQxAddOrder:model.orderNo];
            [weakself pushToWXOrZfb:model];
        }
    }] getRechargeOrderInfoWithMethod:methodType productID:self.selItem.productId productUpdateTime:ServerTimestamp frontPage:@"余额不足弹窗"/*self.frontPage*/];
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


#pragma mark- Getting
- (UIImageView *)bgV {
    if (!_bgV) {
        _bgV = [[UIImageView alloc] init];
        _bgV.image = [GCModuleService imageNamed:@"AlertBg"];
        _bgV.contentMode = UIViewContentModeScaleToFill;
        _bgV.userInteractionEnabled = YES;
    }
    return _bgV;
}
        
 
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Semibold(20);
    }
    return _titleLab;
}
        
 
- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(14);
    }
    return _desLab;
}
        
 
- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton new];
        [_closeBtn setImage:[GCModuleService imageNamed:@"alertRightClose"] forState:UIControlStateNormal];
        WeakSelf(self);
        
        [_closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(self);
            !self.closeBlk?:self.closeBlk();
        }];
    }
    return _closeBtn;
}
        
 
- (NSMutableArray *)itemViewsArr {
    if (!_itemViewsArr) {
        _itemViewsArr = [[NSMutableArray alloc] init];
    }
    return _itemViewsArr;
}
        
 
- (UIButton *)payBtn {
    if (!_payBtn) {
        _payBtn = [UIButton new];
        [_payBtn addTarget:self action:@selector(payAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_payBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_payBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        _payBtn.titleLabel.font = GCFont_Regular(16);
        
        [_payBtn setTitle:@"去充值" forState:UIControlStateNormal];
        
        _payBtn.layer.cornerRadius = 10;
        _payBtn.clipsToBounds = YES;
        
      
    }
    return _payBtn;
}



- (UIButton *)goGainBtn {
    if (!_goGainBtn) {
        _goGainBtn = [UIButton new];
        [_goGainBtn addTarget:self action:@selector(goGainAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_goGainBtn setTitleColor:GCColor_Text1  forState:UIControlStateNormal];
        [_goGainBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Background] forState:UIControlStateNormal];
        _goGainBtn.titleLabel.font = GCFont_Regular(16);
        
        [_goGainBtn setTitle:@"免费赚金币" forState:UIControlStateNormal];
        
        _goGainBtn.layer.cornerRadius = 10;
        _goGainBtn.clipsToBounds = YES;
    }
    return _goGainBtn;
}


- (UIScrollView *)containerScrollView
{
    if(!_containerScrollView){
        _containerScrollView = UIScrollView.new;
    }
    return _containerScrollView;
}

- (NSMutableArray *)payBtnLists
{
    if(!_payBtnLists){
        _payBtnLists = [NSMutableArray array];
    }
    return _payBtnLists;
}


- (UIView *)paySelectView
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
        [self.payBtnLists addObject:btn];
    }
    
    if(self.payBtnLists.count >0){
        self.currentPayIndex = 1;
        [self configPayStyle];
    }
    return view;
}


- (void)switchPayWay:(UIButton *)btn
{
    NSInteger index = btn.tag - 999 +1;
    self.currentPayIndex = index;
    [self configPayStyle];
}

- (void)configPayStyle
{
    if(self.payBtnLists.count <= 0) return;
    if(self.currentPayIndex <= 0) return;
    
    for (UIButton *btn in self.payBtnLists) {
        //btn.backgroundColor = [UIColor colorWithHexString:@"#F5F6FA"];
        btn.layer.borderWidth = 0;
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    }
    NSInteger index = self.currentPayIndex - 1;
    UIButton *cBtn = self.payBtnLists[index];
    cBtn.layer.borderWidth = 1.0f;
    cBtn.layer.borderColor = GCColor_Main.CGColor;
    [cBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
}

@end
