//
//  GCIncomeViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCIncomeViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCWallet.h>

#import <GCPublic/UIButton+Extension.h>
#import "QX9_GCIncomeItemView_MY7.h"

//#import "QX9_GCExchangeViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "TCYGCExchangeHefuView.h"

#import "QX9_GCExchangeRecordViewController_MY7.h"
#import "QX9_GCIncomeAuthViewController_MY7.h"
#import <MWDataSync/MWDataSync.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCWithdrawalRecordListViewController_MY7.h"
#import "QX9_GCFreezeCashOut_MY7.h"
#import "TCYGCExchangeHefuView.h"
#import "QX9_GCSubIncomeViewController_MY7.h"

#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFSegmentView.h>

@interface QX9_GCIncomeViewController_MY7 ()

/// 积分
//@property (nonatomic, strong) QX9_GCIncomeItemView_MY7 * pointV;

/// 邀请收益
//@property (nonatomic, strong) QX9_GCIncomeItemView_MY7 * inviteV;

/// 提现金额
//@property (nonatomic, strong) QX9_GCIncomeItemView_MY7 * moneyV;

/// 积分
@property (nonatomic, strong) UIButton * shopBtn;

/// 提现
@property (nonatomic, strong) UIButton * exchangeBtn;



/// 数据
//@property (nonatomic, strong) GCWallet * model;
@property (nonatomic, strong) NSMutableArray<GCWallethefu *> * model;

@property (nonatomic, strong) NSMutableArray<GCExchangeHefuView *> * views;

@property (nonatomic, strong) UIView * bgView;
@property (nonatomic, strong) UIView * bgViewSuperView;

@property (nonatomic ,strong)QX9_GCSubIncomeViewController_MY7 *chatVc;
@property (nonatomic, strong)QX9_GCSubIncomeViewController_MY7 *activeVc;
@property (nonatomic, strong)QX9_GCSubIncomeViewController_MY7 *promotionVc;
@property (nonatomic, strong) AFPageClient *pageClient;
@property (nonatomic ,strong) NSArray<AFPageItem *>* pageItemList;

@end

@implementation QX9_GCIncomeViewController_MY7


#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    [self createUI];
    [self configPageClient];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(becomeFrontAction) name:UIApplicationDidBecomeActiveNotification object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self setupData];
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    //configuration.style = AFPageClientStylePullItem;
    //configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBarColor = [UIColor colorWithHexString:@"#333333"];
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.clearColor;
    configuration.insets = UIEdgeInsetsMake(0, 50, 0, 50);
    configuration.frame = CGRectMake(0,  0, Screen_W, 44);
    
    configuration.itemSpace = 20;
    configuration.headerViewScrollEnable = YES;
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, Screen_H-NaviBar_H-96 )) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    self.pageClient.backgroundColor = [UIColor clearColor];
    [self.pageClient reloadData];
    self.pageClient.segmentView.backgroundColor = [UIColor clearColor];
    self.pageClient.scrollProxy.showsVerticalScrollIndicator = NO;
}

- (NSArray<AFPageItem*> *)pageItemList
{
    if (!_pageItemList) {
        
        QX9_GCSubIncomeViewController_MY7 *vc2 = QX9_GCSubIncomeViewController_MY7.new;
        vc2.type = GCSubIncomeType_ActiveData;
        self.activeVc = vc2;
        AFPageItem *item2 = [self itemWithChildController:vc2 withTitle:@"活跃详情"];
        
        
        
        QX9_GCSubIncomeViewController_MY7 *vc1 = QX9_GCSubIncomeViewController_MY7.new;
        vc1.type = GCSubIncomeType_ChatData;
        self.chatVc = vc1;
        
        NSString *text = MWCache.user.isMale ?  @"积分分析": @"聊天奖励";
        AFPageItem *item1 = [self itemWithChildController:vc1 withTitle:text];
        
       
        
        QX9_GCSubIncomeViewController_MY7 *vc3 = QX9_GCSubIncomeViewController_MY7.new;
        self.promotionVc = vc3;
        vc3.type = GCSubIncomeType_ProtoData;
        
        AFPageItem *item3 = [self itemWithChildController:vc3 withTitle:@"推广奖励"];
        if (MWCache.user.isMale) {
//            _pageItemList = @[item1,item3];
            _pageItemList = @[item1];
           // _pageItemList = @[item2,item1,item3];
        }else{
//            _pageItemList = @[item2,item1,item3];
            _pageItemList = @[item2,item1];
        }
        
    }
    return _pageItemList;
}

- (AFPageItem *)itemWithChildController:(UIViewController *)childVC withTitle:(NSString *)title
{
    AFPageItem *item = AFPageItem.new;
    item.textColor = [UIColor colorWithHexString:@"#999999"];
    item.selectedTextColor = [UIColor colorWithHexString:@"#333333"];;
    item.font = GCFont_Semibold(14);
    item.selectedFont = GCFont_Semibold(16);
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childVC;
    item.content = title;
    return item;
}

#pragma mark - AFPageClientDelegate

/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return self.pageItemList.count;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = self.pageItemList[index];
    return item;
}

- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) return NO;
    return YES;
}

- (UIView *)headerViewForPageClient:(AFPageClient *)pageClient {
//    return self.bgView;
    return self.bgViewSuperView;
}

#pragma mark- setupData

/// 加载数据
- (void)setupData {
    
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            
            self.model = NSMutableArray.array;
            if (self.views == nil) {
                self.views = NSMutableArray.array;
            }
            for (GCExchangeHefuView *vv in self.views) {
                [vv removeFromSuperview];
            }
            
            int i = 0;
            for (NSDictionary *dic in response.data[@"wallets"]) {
                GCWallethefu *m = [GCWallethefu yy_modelWithJSON:dic];
                
                GCExchangeHefuView *v = [GCExchangeHefuView new];
                v.model = m;
                //                v.backgroundColor = [UIColor greenColor];
                v.frame = CGRectMake(0, 15 + 48*i, Screen_W-40, 38);
                [self.bgView addSubview:v];
//                [v mas_makeConstraints:^(MASConstraintMaker *make) {
//                    make.left.offset(20);
//                    make.right.offset(-20);
//                    make.top.offset(20 + 10 + NaviBar_H + 48*i);
//                    make.height.offset(38);
//                }];
                [self.views addObject:v];
                [self.model addObject:m];
                i++;
            }
            self.bgViewSuperView.frame = CGRectMake(0, 0, Screen_W, 48*i+5+10+10);
            self.bgView.frame = CGRectMake(20, 0, Screen_W-40, 48*i+5+10);
//            [self.bgView mas_remakeConstraints:^(MASConstraintMaker *make) {
//                make.left.offset(20);
//                make.right.offset(-20);
//                make.top.offset(20 + NaviBar_H);
//                make.height.offset(48*i+5+10);
//            }];
            [self.pageClient reloadData];
//            [self.pointV setValue:self.model[0].sumPoint];
//            [self.moneyV setValue:model[0].showWithdrawAmount];
//            if (!GoChat.isAppReviewing) {
//                [self.inviteV setValue:model.inviteRewardPoint];
////                [self.inviteV setValue2:model.pending];
//            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }]getWalletBalanceHefu];
}

#pragma mark- initUI
- (void)createUI {
    self.title = @"我的收益";
    self.view.backgroundColor = GCColor_Background;
    
    self.bgView = [[UIView alloc] initWithFrame:CGRectMake(20, 0, Screen_W-40, 48)];
    self.bgViewSuperView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 48+10)];
    self.bgView.backgroundColor = GCColor_Red;
//    [self.view addSubview:self.bgView];
    [self.bgViewSuperView addSubview:self.bgView];
    GCViewRadius(self.bgView, 20);
//    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.offset(20);
//        make.right.offset(-20);
//        make.top.offset(20 + NaviBar_H);
//        make.height.offset(48);
//    }];
    
//    [self.view addSubview:self.pointV];
//    [self.pointV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.offset(26);
//        make.right.offset(-26);
//        make.top.offset(20 + NaviBar_H);
//    }];
    
//    if (!GoChat.isAppReviewing) {
//        [self.view addSubview:self.inviteV];
//        [self.inviteV mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.left.offset(26);
//            make.right.offset(-26);
//            make.top.equalTo(self.pointV.mas_bottom).offset(16);
//        }];
//    }
    
//    [self.view addSubview:self.moneyV];
//    [self.moneyV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.offset(26);
//        make.right.offset(-26);
//        if (GoChat.isAppReviewing) {
//            make.top.equalTo(self.pointV.mas_bottom).offset(16);
//        } else {
//            make.top.equalTo(self.inviteV.mas_bottom).offset(16);
//        }
//    }];
    

    

    [self.view addSubview:self.shopBtn];
    [self.shopBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-36);
        make.left.offset(20);
        make.width.equalTo(self.view.mas_width).multipliedBy(0.5).offset(-25);
        make.height.mas_equalTo(50);
        
    }];
    
    [self.view addSubview:self.exchangeBtn];
    [self.exchangeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-36);
        make.right.offset(-20);
        make.width.equalTo(self.shopBtn.mas_width);
        make.height.mas_equalTo(50);
    }];
//
//    self.exchangeBtn.hidden = !MWCache.globalConfig.withdrawal;
    
//    __weak typeof(self) weakSelf = self;
//    [self.pointV setGoRecordBlk:^{
//
//        QX9_GCExchangeRecordViewController_MY7 * vc = [[QX9_GCExchangeRecordViewController_MY7 alloc] init];
//        [weakSelf.navigationController pushViewController:vc animated:YES];
//    }];
//    if (_inviteV) {
//        [self.inviteV setGoRecordBlk:^{
//            UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
//            shareVc.hidesBottomBarWhenPushed = YES;
//            [weakSelf.navigationController pushViewController:shareVc animated:YES];
//        }];
//    }

}
#pragma mark- Event

/// 提现清单
- (void)recordAction {
    QX9_GCExchangeRecordViewController_MY7 * vc = [[QX9_GCExchangeRecordViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 积分商城
- (void)shopAction {
//第一个
    [self recordAction];
}

-(void)exchangeAction{
    //第二个
    QX9_GCWithdrawalRecordListViewController_MY7 *vc = [[QX9_GCWithdrawalRecordListViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

/// 后台重新回到当前页面
- (void)becomeFrontAction {
    [self setupData];
}

#pragma mark- Getting

//- (QX9_GCIncomeItemView_MY7 *)pointV {
//   if (!_pointV) {
//       _pointV = [[QX9_GCIncomeItemView_MY7 alloc] init];
//       [_pointV setDes:@"积分余额" icon:@"incomePointIcon" unit:@"积分"];
//       _pointV.showRecordBtn = YES;
//   }
//   return _pointV;
//}
//
//- (QX9_GCIncomeItemView_MY7 *)inviteV {
//   if (!_inviteV) {
//       _inviteV = [[QX9_GCIncomeItemView_MY7 alloc] initWithFrame:CGRectZero style:GCIncomeItemViewStyleDefault];
//       [_inviteV setDes:@"推广收益" icon:@"incomeInviteIcon" unit:@"积分"];
//       _inviteV.showRecordBtn = YES;
//   }
//   return _inviteV;
//}
//
//- (QX9_GCIncomeItemView_MY7 *)moneyV {
//   if (!_moneyV) {
//       _moneyV = [[QX9_GCIncomeItemView_MY7 alloc] init];
//       [_moneyV setDes:@"最多可提现" icon:@"incomeCoinIcon" unit:@"元"];
//       _moneyV.showRecordBtn = YES;
//       [_moneyV setRecordBtnTitle:@"提现记录"];
//       WeakSelf(self)
//       [_moneyV setGoRecordBlk:^{
//           QX9_GCWithdrawalRecordListViewController_MY7 *vc = [[QX9_GCWithdrawalRecordListViewController_MY7 alloc] init];
//           [weakself.navigationController pushViewController:vc animated:YES];
//       }];
//   }
//   return _moneyV;
//}
       
- (UIButton *)exchangeBtn {
   if (!_exchangeBtn) {
       _exchangeBtn = [UIButton new];
       [_exchangeBtn addTarget:self action:@selector(exchangeAction)  forControlEvents:UIControlEventTouchUpInside];
    
       [_exchangeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
       [_exchangeBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
       _exchangeBtn.titleLabel.font = GCFont_Regular(16);
       
       [_exchangeBtn setTitle:@"提现记录" forState:UIControlStateNormal];
       
//       _exchangeBtn.layer.cornerRadius = 10;
//       _exchangeBtn.clipsToBounds = YES;
       GCViewBorderRadius(_exchangeBtn, 25, 1, GCColor_Red);
 
   }
   return _exchangeBtn;
}
       
- (UIButton *)shopBtn {
   if (!_shopBtn) {
       _shopBtn = [UIButton new];
       [_shopBtn addTarget:self action:@selector(shopAction)  forControlEvents:UIControlEventTouchUpInside];
       [_shopBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
       [_shopBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
       _shopBtn.titleLabel.font = GCFont_Regular(16);
       [_shopBtn setTitle:@"积分明细" forState:UIControlStateNormal];
//       _shopBtn.layer.cornerRadius = 10;
//       _shopBtn.clipsToBounds = YES;
       GCViewBorderRadius(_shopBtn, 25, 1, GCColor_Red);
    
   }
   return _shopBtn;
}

@end

