//
//  GCRecommendApplyWaitingViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/7/6.
//

#import "QX9_GCRecommendApplyWaitingViewController_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRecommendApplyWaitingViewController_MY7 ()
//图标
@property (nonatomic, strong) UIImageView *iconView;
//标题
@property (nonatomic, strong) UILabel *titleLab;
//描述
@property (nonatomic, strong) UILabel *descLab;
//去看看
@property (nonatomic, strong) UIButton *goDetailBtn;
@end

@implementation QX9_GCRecommendApplyWaitingViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self.view addSubview:self.iconView];
    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(80);
        make.centerX.mas_equalTo(0);
        make.top.mas_equalTo(110+NaviBar_H);
    }];
    [self.view addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconView.mas_bottom).offset(16);
        make.left.mas_equalTo(85);
        make.right.mas_equalTo(-85);
    }];
    [self.view addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(26);
        make.left.mas_equalTo(85);
        make.right.mas_equalTo(-85);
    }];
    [self.view addSubview:self.goDetailBtn];
    [self.goDetailBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.descLab.mas_bottom).offset(112);
        make.left.mas_equalTo(56);
        make.right.mas_equalTo(-56);
        make.height.mas_equalTo(50);
    }];
}

//点击事件
- (void)goDetailAction {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCInteractionModuleService imageNamed:@"interaction_icon_apply_success"];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = GCFont_Semibold(22);
        _titleLab.textColor = GCColor_Text1;
        _titleLab.textAlignment = NSTextAlignmentCenter;
        _titleLab.text = @"提交成功";
    }
    return _titleLab;
}

- (UILabel *)descLab {
    if (!_descLab) {
        _descLab = [[UILabel alloc] init];
        _descLab.font = GCFont_Regular(14);
        _descLab.textColor = GCColor_Text4;
        _descLab.textAlignment = NSTextAlignmentCenter;
        _descLab.numberOfLines = 2;
        _descLab.text = @"申请上推荐已经提交成功\n请耐心等待运营审核，预计1-3天";
    }
    return _descLab;
}

- (UIButton *)goDetailBtn {
    if (!_goDetailBtn) {
        _goDetailBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_goDetailBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_goDetailBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _goDetailBtn.titleLabel.font = GCFont_Regular(16);
        _goDetailBtn.backgroundColor = GCColor_Red;
        _goDetailBtn.layer.cornerRadius = 10.0f;
        [_goDetailBtn addTarget:self action:@selector(goDetailAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _goDetailBtn;
}

@end
