//
//  GCFamilyJoinRedPackAlertView.m
//  GCIM
//
//  Created by HuanZheng on 2022/5/10.
//

#import "QX9_GCFamilyJoinRedPackAlertView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCFamilyJoinRedPackAlertView_MY7 ()
//背景
@property (nonatomic, strong) UIImageView *bgView;
//头像
@property (nonatomic, strong) UIImageView *iconView;
//标题
@property (nonatomic, strong) UILabel *titleLabel;
//描述
@property (nonatomic, strong) UILabel *descLabel;
//已领红包加入
@property (nonatomic, strong) UILabel *joinedLabel;
//关闭按钮
@property (nonatomic, strong) UIButton *closeBtn;
//加入按钮
@property (nonatomic, strong) UIButton *joinBtn;
@end

@implementation QX9_GCFamilyJoinRedPackAlertView_MY7

- (void)dealloc {
    
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:CGRectMake(0, 0, 241, 350)];
    if (self) {
        [self addSubview:self.bgView];
        [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(34);
            make.size.mas_equalTo(CGSizeMake(46, 46));
            make.centerX.mas_equalTo(0);
        }];
        [self addSubview:self.titleLabel];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.top.mas_equalTo(88);
            make.right.mas_equalTo(-20);
            make.height.mas_equalTo(20);
        }];
        [self addSubview:self.descLabel];
        [self.descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(28);
            make.right.mas_equalTo(-28);
            make.top.equalTo(self.titleLabel.mas_bottom).offset(33);
        }];
        [self addSubview:self.joinedLabel];
        [self.joinedLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(16);
            make.left.mas_equalTo(20);
            make.right.mas_equalTo(-20);
            make.bottom.mas_equalTo(-20);
        }];
        [self addSubview:self.closeBtn];
        [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.top.mas_equalTo(6);
            make.right.mas_equalTo(-6);
        }];
        [self addSubview:self.joinBtn];
        [self.joinBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(215);
            make.size.mas_equalTo(CGSizeMake(161, 38));
            make.centerX.mas_equalTo(0);
        }];
    }
    return self;
}

- (void)setViewModel:(GCFamilyJoinRedPackAlertViewModel *)viewModel {
    _viewModel = viewModel;
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(viewModel.familyIcon)] placeholderImage:PlaceholderImage_UserAvatar];
    self.titleLabel.text = [viewModel getTitle];
    self.descLabel.text = viewModel.familySlogan;
    self.joinedLabel.text = [viewModel getJoinStr];
}

#pragma mark - Action

- (void)closeAction {
    !self.viewModel.closeHandler ?: self.viewModel.closeHandler();
}

- (void)joinAction {
    [self.viewModel checkRedPackValid];
}

#pragma mark - Getter

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] init];
        _bgView.image = [GCIMModuleService imageNamed:@"im_family_join_alert_bg"];
        _bgView.contentMode = UIViewContentModeScaleToFill;
    }
    return _bgView;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
        _iconView.layer.masksToBounds = YES;
        _iconView.layer.cornerRadius = 23;
    }
    return _iconView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(12);
        _titleLabel.textColor = UIColor.whiteColor;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UILabel *)descLabel {
    if (!_descLabel) {
        _descLabel = [[UILabel alloc] init];
        _descLabel.font = GCFont_Regular(18);
        _descLabel.textColor = [UIColor colorWithHexString:@"#FFDF6F"];
        _descLabel.textAlignment = NSTextAlignmentCenter;
        _descLabel.numberOfLines = 2;
        _descLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _descLabel;
}

- (UILabel *)joinedLabel {
    if (!_joinedLabel) {
        _joinedLabel = [[UILabel alloc] init];
        _joinedLabel.font = GCFont_Regular(12);
        _joinedLabel.textColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.6];
        _joinedLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _joinedLabel;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_closeBtn setImage:[GCModuleService imageNamed:@"alertCloseWhite"] forState:UIControlStateNormal];
        [_closeBtn setImageEdgeInsets:UIEdgeInsetsMake(4, 4, 4, 4)];
        [_closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}

- (UIButton *)joinBtn {
    if (!_joinBtn) {
        _joinBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_joinBtn setTitle:@"马上加入领红包" forState:UIControlStateNormal];
        UIImage *maskImg = [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"#DF3932"], [UIColor colorWithHexString:@"#FF4D00"]] type:MWUIImageGradientTypeHorizontal locations:@[@0, @1] size:CGSizeMake(98, 18) cornerRadiusArray:nil];
        [_joinBtn setTitleColor:[UIColor colorWithPatternImage:maskImg] forState:UIControlStateNormal];
        _joinBtn.titleLabel.font = GCFont_Semibold(14);
        _joinBtn.backgroundColor = UIColor.clearColor;
        _joinBtn.layer.cornerRadius = 19.0f;
//        _joinBtn.layer.masksToBounds = YES;
        UIImage *bgImg = [UIImage mwui_imageWithGradientColors:@[[UIColor colorWithHexString:@"#FBF1BD"], [UIColor colorWithHexString:@"#FFEA7A"]] type:MWUIImageGradientTypeVertical locations:@[@0, @1] size:CGSizeMake(161, 38) cornerRadiusArray:@[@19,@19,@19,@19]];
        [_joinBtn setBackgroundImage:bgImg forState:UIControlStateNormal];
        [_joinBtn addTarget:self action:@selector(joinAction) forControlEvents:UIControlEventTouchUpInside];
        _joinBtn.layer.shadowRadius = 4.f;
        _joinBtn.layer.shadowOffset = CGSizeZero;
        _joinBtn.layer.shadowColor = [[UIColor alloc] initWithRed:0.86 green:0.17 blue:0.16 alpha:0.6].CGColor;
    }
    return _joinBtn;
}

@end
