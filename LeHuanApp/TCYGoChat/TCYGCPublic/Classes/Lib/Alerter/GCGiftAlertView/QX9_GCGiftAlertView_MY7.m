//
//  GCGiftAlertView.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/22.
//

#import "QX9_GCGiftAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "QX9_GCGiftCountSelectView_MY7.h"
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <IQKeyboardManager/IQKeyboardManager.h>

@interface QX9_GCGiftAlertView_MY7 ()
@property (nonatomic, strong) UIImageView *bgView;
@property (nonatomic, strong) UIButton *closeBtn;
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIImageView *coinView;
@property (nonatomic, strong) UILabel *coinCountLabel;
@property (nonatomic, strong) UILabel *descLabel;
@property (nonatomic, strong) UIView *descView;
@property (nonatomic, strong) QX9_GCGiftCountSelectView_MY7 *countSelect;
@property (nonatomic, strong) UIButton *sendBtn;
///盲盒标识
@property (nonatomic, strong) UIButton *blineSign;
@end

@implementation QX9_GCGiftAlertView_MY7

- (void)dealloc {
    [self.inputView removeObserverBlocks];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:CGRectMake(0, 0, 240, 318)];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        self.layer.cornerRadius = 16.f;
        [self addSubview:self.bgView];
        [self addSubview:self.iconView];
        [self addSubview:self.closeBtn];
        [self addSubview:self.titleLabel];
        [self addSubview:self.descView];
        [self.descView addSubview:self.coinView];
        [self.descView addSubview:self.coinCountLabel];
        [self.descView addSubview:self.descLabel];
        [self addSubview:self.countSelect];
        [self addSubview:self.sendBtn];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(100, 100));
            make.top.mas_equalTo(40);
            make.centerX.mas_equalTo(0);
        }];
        [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.size.mas_equalTo(CGSizeMake(20, 20));
        }];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.iconView.mas_bottom).offset(16);
            make.height.mas_equalTo(18);
            make.centerX.offset(0);
            make.left.mas_greaterThanOrEqualTo(15);
            make.right.mas_lessThanOrEqualTo(-15);
        }];
     
        [self.descView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.mas_equalTo(0);
            make.top.equalTo(self.titleLabel.mas_bottom).offset(6);
            make.width.mas_greaterThanOrEqualTo(90);
            make.height.mas_equalTo(14);
        }];
        [self.coinView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(12, 12));
            make.centerY.mas_equalTo(0);
        }];
        [self.coinCountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.coinView.mas_right).offset(2);
            make.centerY.mas_equalTo(0);
            make.width.mas_greaterThanOrEqualTo(10);
        }];
        [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.coinCountLabel.mas_right).offset(2);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(0);
        }];
        [self.countSelect mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.size.mas_equalTo(CGSizeMake(100, 32));
            make.centerX.mas_equalTo(0);
            make.top.equalTo(self.descView.mas_bottom).offset(6);
        }];
        [self.sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(188, 44));
            make.centerX.mas_equalTo(0);
            make.top.equalTo(self.countSelect.mas_bottom).offset(16);
        }];
        @weakify(self);
        [self.countSelect addObserverBlockForKeyPath:GCKeyPath(self.countSelect, count) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
            @strongify(self);
            self.viewModel.count = ((NSNumber *)newVal).integerValue;
            self.coinCountLabel.text = self.viewModel.coinCount;
            self.descLabel.text = self.viewModel.effect;
        }];
    }
    return self;
}

- (void)setViewModel:(GCGiftAlertViewModel *)viewModel {
    _viewModel = viewModel;
    if (viewModel.iconUrl.length) {
        [self.iconView sd_setImageWithURL:[NSURL URLWithString:[viewModel.iconUrl gc_imageUrlWithQuality:60]] placeholderImage:PlaceholderImage_Default];
    } else {
        self.iconView.image = PlaceholderImage_Default;
    }
    self.titleLabel.text = viewModel.giftName;
    self.coinCountLabel.text = viewModel.coinCount;
    self.descLabel.text = viewModel.effect;
    self.countSelect.count = viewModel.count;
    self.countSelect.selectDataSource = viewModel.items;
    
    self.countSelect.giftType = viewModel.isBlind ? GCGiftTypeBindBox : GCGiftTypeNormal;
    
    [self.titleLabel mas_updateConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(viewModel.isBlind ? -24 :0);
    }];
    
    if (viewModel.coinCount.length <= 0) {
        self.coinCountLabel.hidden = YES;
        self.coinView.hidden = YES;
    }else{
        self.coinCountLabel.hidden = NO;
        self.coinView.hidden = NO;
    }

    NSString *btnTitle = @"送出";
    switch (viewModel.sendType) {
        case GCGiftAlertViewSendType_Continue:
            btnTitle = viewModel.isBlind ? @"继续赠送盲盒" : @"继续赠送";
            break;
        case GCGiftAlertViewSendType_Return:
            btnTitle = viewModel.isBlind ? @"回赠盲盒" : @"回赠";
            break;
        case GCGiftAlertViewSendType_FollowSend:
            btnTitle = @"我也要送";
            break;
        default:
            break;
    }
    if (viewModel.isBlind) {
        //盲盒干掉
        self.blineSign.hidden = NO;
        NSString *goldStr = [NSString stringWithFormat:@"(%lld金币)",viewModel.blindCoin/100];
        
        NSString *finalStr = [NSString stringWithFormat:@"%@%@",btnTitle,goldStr];
        NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:finalStr];
        
        NSRange rangeTitle = [finalStr rangeOfString:btnTitle];
        NSRange rangeGold = [finalStr rangeOfString:goldStr];

        [attStr addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:rangeTitle];
        [attStr addAttribute:NSFontAttributeName value:GCFont_Regular(16) range:rangeTitle];
        [attStr addAttribute:NSForegroundColorAttributeName value:[UIColor whiteColor] range:rangeGold];
        [attStr addAttribute:NSFontAttributeName value:GCFont_Regular(10) range:rangeGold];

        
        [_sendBtn setAttributedTitle:attStr forState:UIControlStateNormal];

    } else {
        [_sendBtn setTitle:btnTitle forState:UIControlStateNormal];
    }
    
}

//点击关闭事件
- (void)closeAction {
    [[IQKeyboardManager sharedManager] resignFirstResponder];
    !self.viewModel.closeClickHanlder ?: self.viewModel.closeClickHanlder();
}

//点击底部按钮事件
- (void)sendAction {
    !self.viewModel.didClickEnsureHandler ?: self.viewModel.didClickEnsureHandler();
}

#pragma mark - Getter

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCGiftModuleService imageNamed:@"gift_bg_alert"];
    }
    return _bgView;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_closeBtn mwui_setEnlargeEdgeWithLen:10];
        [_closeBtn setImage:[GCGiftModuleService imageNamed:@"gift_icon_alert_close"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(14);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UIImageView *)coinView {
    if (!_coinView) {
        _coinView = [[UIImageView alloc] init];
        _coinView.image = [GCGiftModuleService imageNamed:@"gift_icon_coin"];
        _coinView.hidden = YES;
    }
    return _coinView;
}

- (UILabel *)coinCountLabel {
    if (!_coinCountLabel) {
        _coinCountLabel = [[UILabel alloc] init];
        _coinCountLabel.font = GCFont_Regular(11);
        _coinCountLabel.textColor = GCColor_Text3;
        _coinCountLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _coinCountLabel;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = GCFont_Regular(11);
        _descLabel.textColor = GCColor_Text3;
        _descLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _descLabel;
}

- (QX9_GCGiftCountSelectView_MY7 *)countSelect {
    if (!_countSelect) {
        _countSelect = [[QX9_GCGiftCountSelectView_MY7 alloc] init];
        _countSelect.backgroundColor = UIColor.whiteColor;
        _countSelect.layer.cornerRadius = 8.f;
    }
    return _countSelect;
}

- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_sendBtn setTitle:@"我也要送" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _sendBtn.titleLabel.font = GCFont_Regular(16);
        _sendBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _sendBtn.layer.cornerRadius = 10.0f;
        [_sendBtn addTarget:self action:@selector(sendAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendBtn;
}

- (UIView *)descView {
    if (!_descView) {
        _descView = [[UIView alloc] init];
    }
    return _descView;
}

- (UIButton *)blineSign {
    if (!_blineSign) {
        _blineSign = [UIButton new];
        _blineSign.contentEdgeInsets = UIEdgeInsetsMake(2, 4, 2, 4);
        [_blineSign setTitle:@"来自盲盒" forState:UIControlStateNormal];
        [_blineSign setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        [_blineSign roundCornerRadius:4 borderWidth:0 borderColor:nil];
        _blineSign.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:.8];
        _blineSign.titleLabel.font = GCFont_Regular(10);
        _blineSign.userInteractionEnabled = NO;
        _blineSign.hidden = YES;
        [self addSubview:_blineSign];
        [_blineSign mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.titleLabel.mas_right).offset(2);
            make.centerY.equalTo(self.titleLabel.mas_centerY);
            make.height.mas_equalTo(16);
            make.width.mas_equalTo(48);
        }];

    }
    return _blineSign;
}

@end
