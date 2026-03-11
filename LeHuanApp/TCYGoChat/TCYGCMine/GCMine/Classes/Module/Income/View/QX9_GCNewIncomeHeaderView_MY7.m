//
//  QX9_GCNewIncomeHeaderView_MY7.m
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import "QX9_GCNewIncomeHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIView+Gradient.h"
#import "GCWallet.h"
#import "TCYGCApi+Home.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCFreezeCashOut_MY7.h"
#import "TCYGCApi+Mine.h"
#import "QX9_GCIncomeAuthViewController_MY7.h"
#import "QX9_GCExchangeRecordViewController_MY7.h"
#import "QX9_GCWithdrawalRecordListViewController_MY7.h"
#import "UIView+SDCorner.h"
#import "UIButton+Extension.h"
#import "UIView+Gradient.h"
//#import "QX9_GCIncomeItemView_MY7.h"
#import <GCPublic/GCWallet.h>
#import "QX9_GCExchangeViewController_MY7.h"

@interface QX9_GCNewIncomeHeaderView_MY7 ()

@property (nonatomic ,strong)UILabel *jifenLabel;


@end

@implementation QX9_GCNewIncomeHeaderView_MY7

- (void)dealloc
{
    GCLog(@"【♻️ dealloc ♻️】 %@",NSStringFromClass([self class]));
}


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        [self setUpUI];
    }
    return self;
}




- (void)setUpUI
{
    CGFloat topY = 12;
    CGFloat firstContainerH = 120;
    CGFloat f_s_y = 12;
    CGFloat secondContainerH = 120;
    
    UIView *firstContainer = UIView.new;
    firstContainer.backgroundColor = UIColor.whiteColor;
    [self addSubview:firstContainer];
    
    CGFloat offsetX = 12;
    GCViewRadius(firstContainer, 16);
    [firstContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topY);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.height.equalTo(@(firstContainerH));
    }];
    [self configFirstView:firstContainer];

    UIView *secondContainer = UIView.new;
    secondContainer.backgroundColor = UIColor.whiteColor;
    GCViewRadius(secondContainer, 16);
    [self addSubview:secondContainer];
    
    [secondContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(firstContainer.mas_bottom).offset(f_s_y);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.height.equalTo(@(secondContainerH));
    }];
    [self configSecondView:secondContainer];
    
}

- (void)configFirstView:(UIView *)containerV
{
   
    UILabel *titleLb = UILabel.new;
    titleLb.font = GCFont(14);
    [containerV addSubview:titleLb];
    titleLb.text = @"积分余额（积分)";
    titleLb.textColor = [UIColor colorWithHexString:@"#676767"];
    
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(26);
        make.left.offset(24);
        make.height.equalTo(@(20));
    }];
    
    
    UILabel *jifeLabel = UILabel.new;
    jifeLabel.font = GCFont(30);
    jifeLabel.textColor = [UIColor colorWithHexString:@"#000000"];
    [containerV addSubview:jifeLabel];
    self.jifenLabel = jifeLabel;
    
    [jifeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLb.mas_bottom).offset(10);
        make.left.offset(24);
    }];
   
    UIImageView *iconImgV = UIImageView.new;
    iconImgV.image = [GCMineModuleService imageNamed:@"income_dun"];
    [containerV addSubview:iconImgV];
    [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.right.offset(-20);
    }];
    
}


- (void)configSecondView:(UIView *)containerV
{
    NSArray *titles = @[@"积分明细",@"提现记录",@"积分兑换"];
    NSArray *images = @[@"income_jf_list",@"income_cash_history",@"income_jf_change"];
    
    if (MWCache.user.isMale) {
       // titles = @[@"积分明细",@"提现记录"];
        //images = @[@"income_jf_list",@"income_cash_history"];
    }
    CGFloat offsetX = 12;
    CGFloat containerW = Screen_W - offsetX*2;

    CGFloat btnWidth = containerW/3.0f;
    
    for (NSInteger i =0; i<titles.count; i++) {
        CGFloat btnX = btnWidth*i;
        UIButton *aButton = UIButton.new;
        [containerV addSubview:aButton];
        [aButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.offset(0);
            make.width.equalTo(@(btnWidth));
            make.left.offset(btnX);
        }];
        aButton.titleLabel.font = GCFont(12);
        [aButton setTitleColor:[UIColor colorWithHexString:@"#999999"] forState:UIControlStateNormal];
        [aButton setImage:[GCMineModuleService imageNamed:images[i]] forState:UIControlStateNormal];
        [aButton setTitle:titles[i] forState:UIControlStateNormal];
        [aButton addTarget:self action:@selector(btnActions:) forControlEvents:UIControlEventTouchUpInside];
        aButton.tag = 100 +i;
        [aButton layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleTop imageTitleSpace:5];
        
    }
    
}
//- (UILabel *)jifenLabel
//{
//    if (!_jifenLabel) {
//        _jifenLabel = UILabel.new;
//        _jifenLabel.font = GCFont_Bold(22);
//        _jifenLabel.textColor = [UIColor whiteColor];
//    }
//    return _jifenLabel;
//}







#pragma mark - actions


- (void)gotoActiveDataVc
{
//    [[[GCApi.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
//        if (response.isSuccess) {
//            NSDictionary *dic = response.data;
//            NSString * token = dic[@"token"];
//            if (token) {
//                NSString * cashUrlStr =  [NSString stringWithFormat:@"%@?sign=%@",[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeCashout],token];
//                UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:cashUrlStr];
//                [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
//            }
//        }
//    }]   getHttpToken];
    QX9_GCExchangeViewController_MY7 *ctl = [QX9_GCExchangeViewController_MY7 new];
    ctl.model = self.model;
    [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
}


- (void)exchangeActions
{
    //判断认证状态 是否符合条件
    if (MWCache.user.idAuth && MWCache.user.realAuth && MWCache.user.phone) {
        // 获取http的token
        WeakSelf(self);
        [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:QX9_GCFreezeCashOut_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
            if(!response.isSuccess) return;
            QX9_GCFreezeCashOut_MY7 *model = (QX9_GCFreezeCashOut_MY7 *)response.data;
            if(model.IsFreeze){
                [MWAlerter alertTitle:@"提示" msg:model.tips ?: @"" leftTitle:nil leftAction:nil rightTitle:@"联系客服" rightAction:^(MWAlerter *alerter) {
                    [GCMineModuleService pushCustomerServiceViewController];
                } hideWhenTouchOutside:NO];
                return;
            }
            
            [weakself gotoActiveDataVc];
                    
        }] requestFreezeWithDrawal];
        
    } else {
        
        QX9_GCIncomeAuthViewController_MY7 * vc = [[QX9_GCIncomeAuthViewController_MY7 alloc] init];
        [vc setGoExchangeBlk:^{
            [self exchangeActions];
        }];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    }
}



- (void)btnActions:(UIButton *)btn
{
    NSInteger index = btn.tag - 100;
    if (index == 0) {
        QX9_GCExchangeRecordViewController_MY7 * vc = [[QX9_GCExchangeRecordViewController_MY7 alloc] init];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    }else if (index == 1){
        QX9_GCWithdrawalRecordListViewController_MY7 *vc = [[QX9_GCWithdrawalRecordListViewController_MY7 alloc] init];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    }else{
        [self exchangeActions];
    }
}

#pragma mark - getter
+ (CGFloat)height
{
    CGFloat topY = 12;
    CGFloat firstContainerH = 120;
    CGFloat f_s_y = 12;
    CGFloat secondContainerH = 120;

    CGFloat height = topY + firstContainerH + f_s_y + secondContainerH + 12;
    return height;
}




- (void)updateWithWalletData:(GCWallet *)walletData
{
    
   // float sumCoin = [walletData.showPoint floatValue] + [walletData.showWithdrawAmount floatValue];
    float sumCoin = [walletData.showPoint floatValue] + [walletData.inviteRewardPoint floatValue];
    NSString *jifen = [NSString stringWithFormat:@"%.2f",sumCoin];
    self.jifenLabel.text = [NSString stringWithFormat:@"%@",jifen];
    
}



@end
