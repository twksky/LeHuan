//
//  GCHotChatGiftView.m
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//

#import "QX9_GCHotChatGiftView_MY7.h"
#import "QX9_GCStrokeLabel_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIImage+MWExtension.h"
#import "NSObject+YYAddForKVO.h"
#import <YYCategories/YYCategoriesMacro.h>

@interface QX9_GCHotChatGiftView_MY7 ()
//蒙层+圈
@property (nonatomic, strong) UIImageView *maskView;
//动画蒙层
@property (nonatomic, strong) MOAnimationView *maskAnimationView;
//底部文字
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7 *textLabel;
//金币背景
@property (nonatomic, strong) UIImageView *coinBgView;
//金币icon
@property (nonatomic, strong) UIImageView *coinIconView;
//金币数
@property (nonatomic, strong) UILabel *coinNumLabel;
@end

@implementation QX9_GCHotChatGiftView_MY7

- (void)dealloc {
    [self.viewModel removeObserverBlocks];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.maskView];
        [self.maskView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.maskAnimationView];
        [self.maskAnimationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.giftView];
        [self.giftView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(GCScaleFloat(38), GCScaleFloat(38)));
            make.centerY.mas_equalTo(0);
            make.centerX.mas_equalTo(0);
        }];
        [self addSubview:self.textLabel];
        [self.textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(0);
            make.bottom.mas_equalTo(-GCScaleFloat(2));
            make.height.mas_equalTo(12);
        }];
        [self addSubview:self.coinBgView];
        [self.coinBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.giftView.mas_bottom).offset(-3);
            make.height.mas_equalTo(12);
            make.centerX.mas_equalTo(0);
            make.width.mas_greaterThanOrEqualTo(24);
        }];
        [self.coinBgView addSubview:self.coinIconView];
        [self.coinIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(10, 10));
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(4);
        }];
        [self.coinBgView addSubview:self.coinNumLabel];
        [self.coinNumLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.coinIconView.mas_right).offset(2);
            make.right.mas_equalTo(-4);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 点击事件
- (void)tapAction {
    !self.viewModel.didClickHandler ?: self.viewModel.didClickHandler(self.viewModel);
}

/// 刷新cell
- (void)forceReloadCell {
    [self.giftView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(self.viewModel.giftIconUrl)]];
    self.giftView.alpha = self.viewModel.isActivated ? 1.0 : 0.2;
    self.textLabel.text = self.viewModel.showText;
    if (self.viewModel.isActivated) {
        self.coinBgView.hidden = YES;
        self.maskAnimationView.hidden = NO;
        @weakify(self);
        [self.maskAnimationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
            @strongify(self);
            self.viewModel.firstAnimationComplete = complete;
        }];
    } else {
        self.coinNumLabel.text = self.viewModel.coinNumStr;
        self.coinBgView.hidden = NO;
        self.maskAnimationView.hidden = YES;
    }
}

#pragma mark - Setter

- (void)setViewModel:(QX9_GCHotChatGiftViewModel_MY7 *)viewModel {
    _viewModel = viewModel;
    [self forceReloadCell];
    [self.viewModel removeObserverBlocks];
    @weakify(self);
    [self.viewModel addObserverBlockForKeyPath:GCKeyPath(self.viewModel, isActivated) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        BOOL isActivated = ((NSNumber *)newVal).boolValue;
        if (isActivated) {
            self.coinBgView.hidden = YES;
            self.maskAnimationView.hidden = NO;
            self.giftView.alpha = 1;
            [self.maskAnimationView playWithPlayTimes:1 completeBlock:^(BOOL complete) {
                
            }];
        } else {
            self.coinNumLabel.text = viewModel.coinNumStr;
            self.coinBgView.hidden = NO;
            self.maskAnimationView.hidden = YES;
            self.giftView.alpha = 0.2;
        }
        self.textLabel.text = viewModel.showText;
    }];
    [self.viewModel addObserverBlockForKeyPath:GCKeyPath(self.viewModel, giftId) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self forceReloadCell];
    }];
}

#pragma mark - Getter

- (UIImageView *)giftView {
    if (!_giftView) {
        _giftView = [[UIImageView alloc] init];
        _giftView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _giftView;
}

- (UIImageView *)maskView {
    if (!_maskView) {
        _maskView = [[UIImageView alloc] init];
        _maskView.contentMode = UIViewContentModeScaleAspectFill;
        _maskView.image = [GCIMModuleService imageNamed:@"hotchat_gift_mask"];
    }
    return _maskView;
}

- (QX9_GCStrokeLabel_MY7 *)textLabel {
    if (!_textLabel) {
        _textLabel = [[QX9_GCStrokeLabel_MY7 alloc] init];
        _textLabel.font = GCFont_Regular(10);
        _textLabel.textColor = UIColor.whiteColor;
        _textLabel.strokeColor = [UIColor colorWithHexString:@"#A170FF" alpha:0.73];
        _textLabel.strokeWidth = 3;
        _textLabel.layer.shadowRadius = 6;
        _textLabel.layer.shadowColor = [UIColor colorWithHexString:@"#A170FF" alpha:1.0].CGColor;
        _textLabel.layer.shadowOffset = CGSizeMake(0, 0);
        _textLabel.layer.shadowOpacity = 1.0;
        _textLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _textLabel;
}

- (UIImageView *)coinBgView {
    if (!_coinBgView) {
        _coinBgView = [[UIImageView alloc] init];
        _coinBgView.layer.masksToBounds = YES;
        _coinBgView.layer.cornerRadius = 4.f;
        UIColor *color1 = [UIColor colorWithHexString:@"#54C7FF"];
        UIColor *color2 = [UIColor colorWithHexString:@"#874BE8"];
        UIImage *gradientImg = [UIImage mwui_imageWithGradientColors:@[color1, color2] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(32, 12) cornerRadiusArray:nil];
        _coinBgView.image = gradientImg;
    }
    return _coinBgView;
}

- (UIImageView *)coinIconView {
    if (!_coinIconView) {
        _coinIconView = [[UIImageView alloc] init];
        _coinIconView.image = [GCIMModuleService imageNamed:@"airdrop_detail_coin"];
    }
    return _coinIconView;
}

- (UILabel *)coinNumLabel {
    if (!_coinNumLabel) {
        _coinNumLabel = [[UILabel alloc] init];
        _coinNumLabel.font = GCFont_GilroyRegular(11);
        _coinNumLabel.textColor = UIColor.whiteColor;
        _coinNumLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _coinNumLabel;
}

- (MOAnimationView *)maskAnimationView {
    if (!_maskAnimationView) {
        _maskAnimationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
        bundle = [NSBundle bundleWithURL:url];
        [_maskAnimationView makeAnimationWithName:@"im_hotchat_bubble" subdirectory:@"Json" bundle:bundle];
        _maskAnimationView.hidden = YES;
    }
    return _maskAnimationView;
}

@end
