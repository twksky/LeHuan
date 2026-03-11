//
//  GCExchangeHefuView.m
//  AFBrowser
//
//  Created by Apple on 2025/3/12.
//

#import "TCYGCExchangeHefuView.h"
#import <GCPublic/GCWallet.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCFreezeCashOut_MY7.h"
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/UIButton+Extension.h>
//#import "QX9_GCIncomeItemView_MY7.h"

//#import "QX9_GCExchangeViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "TCYGCExchangeHefuView.h"
#import <MWToast/MWToast.h>

#import "QX9_GCExchangeRecordViewController_MY7.h"
#import "QX9_GCIncomeAuthViewController_MY7.h"
#import <MWDataSync/MWDataSync.h>
#import <GCPublic/MWDataSync+Extension.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCWithdrawalRecordListViewController_MY7.h"
#import "QX9_GCFreezeCashOut_MY7.h"
#import "TCYGCExchangeHefuView.h"
#import "QX9_GCExchangeViewController_MY7.h"
#import "TCYGCExchangeAgreementAlertView.h"

@interface TCYGCExchangeHefuView ()

/// hefu
@property (nonatomic, strong) UILabel * hefulabel;

///
@property (nonatomic, strong) UILabel * sumPointLabel;

/// duihuan
@property (nonatomic, strong) UIButton * duihuanBtn;

        

@end

@interface GCSignFissionRsp : NSObject
@property (nonatomic, assign) BOOL needSign;
@property (nonatomic, copy) NSString *contract;
@end
@implementation GCSignFissionRsp
@end

@implementation TCYGCExchangeHefuView

/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

-(void)setModel:(GCWallethefu *)model{
    _model = model;
    if (!_hefulabel) {
        _hefulabel = [[UILabel alloc] init];
        _hefulabel.textColor = [UIColor colorWithHexString:@"#FFFFFF"];
        _hefulabel.textAlignment = NSTextAlignmentLeft;
        _hefulabel.font = GCFont_Regular(12);
        [self addSubview:_hefulabel];
        _hefulabel.text = [NSString stringWithFormat:@"%@积分剩余:",model.servName];
        [_hefulabel sizeToFit];
        [_hefulabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.top.mas_equalTo(10);
            make.width.equalTo(@(_hefulabel.intrinsicContentSize.width));
        }];
    }
    
    if (!_sumPointLabel) {
        _sumPointLabel = [[UILabel alloc] init];
        _sumPointLabel.textColor = [UIColor colorWithHexString:@"#FFFFFF"];
        _sumPointLabel.textAlignment = NSTextAlignmentLeft;
        _sumPointLabel.font = GCFont_SFMedium(18);
        [self addSubview:_sumPointLabel];
        _sumPointLabel.text = [NSString stringWithFormat:@"%@",model.sumPoint];
        [_sumPointLabel sizeToFit];
        [_sumPointLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(_hefulabel.mas_right).offset(5);
            make.centerY.equalTo(_hefulabel.mas_centerY).offset(0);
            make.width.equalTo(@(_sumPointLabel.intrinsicContentSize.width));
        }];
    }
    
    if (!_duihuanBtn) {
        _duihuanBtn = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W, 10, 60, 28)];
        [_duihuanBtn setTitle:@"兑换" forState:0];
        [_duihuanBtn setTitleColor:[UIColor whiteColor] forState:0];
        _duihuanBtn.titleLabel.font = GCFont_Regular(14);
        _duihuanBtn.backgroundColor = [UIColor colorWithWhite:1 alpha:0.1];
        [_duihuanBtn addTarget:self action:@selector(exchangeAction)  forControlEvents:UIControlEventTouchUpInside];
        GCViewBorderRadius(_duihuanBtn, 14, 1, [UIColor whiteColor]);
        [self addSubview:_duihuanBtn];
        [_duihuanBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@60);
            make.height.equalTo(@28);
            make.right.equalTo(@-25);
            make.centerY.equalTo(_hefulabel.mas_centerY).offset(0);
        }];
    }
}

/// 提现
- (void)exchangeAction {
    
    // 首先检查是否需要显示协议弹窗
    [self checkAgreementBeforeExchange];
}

/// 检查协议并处理兑换逻辑
- (void)checkAgreementBeforeExchange {

    WeakSelf(self);
    NSDictionary * param = @{
        @"sign" : @(NO),
    };
    [[[[[self.api makeDataClass:GCSignFissionRsp.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            
            GCSignFissionRsp *model = response.data;
            
            if (model.needSign && (model.contract.length>0)) {
                [GCExchangeAgreementAlertView showWithImageUrl:model.contract completion:^(BOOL agreed) {
                    if (agreed) {
                        // 用户同意协议，继续执行兑换逻辑
                        
                        WeakSelf(self);
                        NSDictionary * param = @{
                            @"sign" : @(YES),
                        };
                        [[[[[self.api makeDataClass:GCSignFissionRsp.class] makeCompletionHandler:^(MWResponseModel *response) {
                            StrongSelf(self);
                            
                        }] makeParameters:param] makeReqOp:(GCReqOp_SignFissionRsp)] SOCKET];
                        
                        [self proceedWithExchange];
                    } else {
                        // 用户不同意协议，不执行兑换
                        [MWAlerter alertTitle:@"提示" msg:@"请先阅读并同意提现须知协议" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:nil hideWhenTouchOutside:NO];
                    }
                }];
            }else{
                [self proceedWithExchange];
            }
        
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_SignFissionRsp)] SOCKET];
    
}

/// 执行兑换逻辑
- (void)proceedWithExchange {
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
        
        //认证条件不满足到认证列表界面
        QX9_GCIncomeAuthViewController_MY7 * vc = [[QX9_GCIncomeAuthViewController_MY7 alloc] init];
        [vc setGoExchangeBlk:^{
            [self exchangeAction];
        }];
        [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    }
}

/// 从服务端获取协议图片URL
- (NSString *)getAgreementImageUrlFromServer {
    // TODO: 这里应该调用真实的API获取协议图片URL
    // 示例API调用：
    // [[[GCApi.api makeHudOption:MWProgressHudOptionNone] makeCompletionHandler:^(MWResponseModel *response) {
    //     if (response.isSuccess) {
    //         NSDictionary *data = response.data;
    //         NSString *imageUrl = data[@"agreement_image_url"];
    //         // 处理返回的图片URL
    //     }
    // }] getAgreementImageUrl];
    
    // 暂时返回模拟数据，实际项目中需要替换为真实的API调用
    return @"https://example.com/agreement_image.jpg";
}

/// 从服务端判断是否需要显示协议
- (BOOL)shouldShowAgreementFromServer {
    // TODO: 这里应该调用真实的API判断是否需要显示协议
    // 示例API调用：
    // [[[GCApi.api makeHudOption:MWProgressHudOptionNone] makeCompletionHandler:^(MWResponseModel *response) {
    //     if (response.isSuccess) {
    //         NSDictionary *data = response.data;
    //         BOOL needShow = [data[@"need_show_agreement"] boolValue];
    //         // 处理返回的结果
    //     }
    // }] checkAgreementStatus];
    
    // 可以根据以下条件判断：
    // 1. 用户是否首次提现
    // 2. 服务器配置是否需要显示协议
    // 3. 用户是否已经同意过协议
    // 4. 协议版本是否有更新
    
    // 暂时返回YES用于测试
    return YES;
}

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
    //tixian
    QX9_GCExchangeViewController_MY7 *ctl = [QX9_GCExchangeViewController_MY7 new];
    ctl.model = self.model;
    [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
}

@end
