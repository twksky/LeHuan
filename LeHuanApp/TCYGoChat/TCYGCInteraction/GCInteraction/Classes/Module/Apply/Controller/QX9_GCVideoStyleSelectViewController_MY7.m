//
//  GCVideoStyleSelectViewController.m
//  GCInteraction
//
//  Created by HuanZheng on 2022/7/7.
//

#import "QX9_GCVideoStyleSelectViewController_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCVideoStyleSelectViewController_MY7 ()
//图片显示区域
@property (nonatomic, strong) UIImageView *imageView;
//原图显示选项
@property (nonatomic, strong) UIButton *originOptionBtn;
//正方形显示
@property (nonatomic, strong) UIButton *squreOptionBtn;
//完成
@property (nonatomic, strong) UIButton *doneBtn;
@end

@implementation QX9_GCVideoStyleSelectViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
}

- (void)setupViews {
    self.view.backgroundColor = UIColor.blackColor;
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.textColor = UIColor.whiteColor;
    titleLabel.text = @"视频剪裁";
    titleLabel.font = GCFont_Semibold(16);
    titleLabel.textAlignment = NSTextAlignmentCenter;
    self.navigationItem.titleView = titleLabel;

    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"]  forState:UIControlStateNormal];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:backBtn];
    self.navigationController.navigationBar.backgroundColor = UIColor.clearColor;
    
    [self.view addSubview:self.imageView];
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(Screen_W);
        make.centerX.mas_equalTo(0);
        make.centerY.mas_equalTo(0);
    }];
    [self.view addSubview:self.originOptionBtn];
    [self.originOptionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(70);
        make.size.mas_equalTo(CGSizeMake(86, 22));
        make.top.equalTo(self.imageView.mas_bottom).offset(10);
    }];
    [self.view addSubview:self.squreOptionBtn];
    [self.squreOptionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-70);
        make.size.mas_equalTo(CGSizeMake(110, 22));
        make.top.equalTo(self.imageView.mas_bottom).offset(10);
    }];
    [self.view addSubview:self.doneBtn];
    [self.doneBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(52, 30));
        make.right.mas_equalTo(-12);
        make.bottom.mas_equalTo(-(SafeArea_H+6));
    }];
}

#pragma makr - Action

/// 返回
- (void)backAction {
    !self.backHandler ?: self.backHandler();
}

/// 完成
- (void)doneAction {
    !self.doneHandler ?: self.doneHandler(self.squreOptionBtn.isSelected);
}

/// 选择原视频显示
- (void)originOptionSelectAction {
    self.originOptionBtn.selected = YES;
    self.squreOptionBtn.selected = NO;
    _imageView.contentMode = UIViewContentModeScaleAspectFit;
}

/// 选择正方形显示
- (void)squreOptionSelectAction {
    self.originOptionBtn.selected = NO;
    self.squreOptionBtn.selected = YES;
    _imageView.contentMode = UIViewContentModeScaleAspectFill;
}

#pragma mark - Setter

- (void)setCoverImg:(UIImage *)coverImg {
    _coverImg = coverImg;
    self.imageView.image = coverImg;
}

#pragma mark - Getter

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        _imageView.backgroundColor = GCColorFromString(@"#222222");
        _imageView.layer.masksToBounds = YES;
    }
    return _imageView;
}

- (UIButton *)originOptionBtn {
    if (!_originOptionBtn) {
        _originOptionBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_originOptionBtn setTitle:@"原视频展示" forState:UIControlStateNormal];
        [_originOptionBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [_originOptionBtn setTitleColor:GCColor_Red forState:UIControlStateSelected];
        [_originOptionBtn setImage:[GCInteractionModuleService imageNamed:@"interaction_icon_option_nomal"] forState:UIControlStateNormal];
        [_originOptionBtn setImage:[GCInteractionModuleService imageNamed:@"interaction_icon_option_selected"] forState:UIControlStateSelected];
        _originOptionBtn.selected = YES;
        _originOptionBtn.titleLabel.font = GCFont_Regular(12);
        _originOptionBtn.backgroundColor = UIColor.clearColor;
        [_originOptionBtn addTarget:self action:@selector(originOptionSelectAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _originOptionBtn;
}

- (UIButton *)squreOptionBtn {
    if (!_squreOptionBtn) {
        _squreOptionBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_squreOptionBtn setTitle:@"正方形视频展示" forState:UIControlStateNormal];
        [_squreOptionBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [_squreOptionBtn setTitleColor:GCColor_Red forState:UIControlStateSelected];
        [_squreOptionBtn setImage:[GCInteractionModuleService imageNamed:@"interaction_icon_option_nomal"] forState:UIControlStateNormal];
        [_squreOptionBtn setImage:[GCInteractionModuleService imageNamed:@"interaction_icon_option_selected"] forState:UIControlStateSelected];
        _squreOptionBtn.backgroundColor = UIColor.clearColor;
        _squreOptionBtn.titleLabel.font = GCFont_Regular(12);
        [_squreOptionBtn addTarget:self action:@selector(squreOptionSelectAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _squreOptionBtn;
}

- (UIButton *)doneBtn {
    if (!_doneBtn) {
        _doneBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_doneBtn setTitle:@"完成" forState:UIControlStateNormal];
        [_doneBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _doneBtn.titleLabel.font = GCFont_Regular(14);
        _doneBtn.backgroundColor = GCColor_Red;
        _doneBtn.layer.cornerRadius = 15.0f;
        _doneBtn.layer.masksToBounds = YES;
        [_doneBtn addTarget:self action:@selector(doneAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _doneBtn;
}

@end
