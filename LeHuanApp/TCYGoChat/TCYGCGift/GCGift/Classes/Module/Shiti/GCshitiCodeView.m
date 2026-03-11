//
//  GCshitiCodeView.m
//  GCGift
//
//  Created by twksky on 2025/12/15.
//

#import "GCshitiCodeView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>

@interface GCshitiCodeView ()

/// 半透明背景遮罩
@property (nonatomic, strong) UIView *overlayView;

/// 主卡片容器
@property (nonatomic, strong) UIView *cardView;

/// 渐变背景层
@property (nonatomic, strong) CAGradientLayer *gradientLayer;

/// 标题标签
@property (nonatomic, strong) UILabel *titleLabel;

/// 券码标签
@property (nonatomic, strong) UILabel *codeLabel;

/// 复制按钮
@property (nonatomic, strong) UIButton *codeCopyButton;

/// 关闭按钮
@property (nonatomic, strong) UIButton *closeButton;

@end

@implementation GCshitiCodeView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
    self.backgroundColor = [UIColor clearColor];
    
    // 半透明背景遮罩
    self.overlayView = [[UIView alloc] init];
    self.overlayView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    [self addSubview:self.overlayView];
    
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(overlayTapped:)];
    [self.overlayView addGestureRecognizer:tapGesture];
    
    [self.overlayView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    // 主卡片容器
    self.cardView = [[UIView alloc] init];
    self.cardView.layer.cornerRadius = 16;
    self.cardView.clipsToBounds = YES;
    [self addSubview:self.cardView];
    
    [self.cardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.centerY.equalTo(self).offset(-20);
        make.width.mas_equalTo(300);
        make.height.mas_equalTo(360);
    }];
    
    // 渐变背景：顶部偏黄到底部白
    self.gradientLayer = [CAGradientLayer layer];
    self.gradientLayer.colors = @[
        (id)[UIColor colorWithRed:1.0 green:0.98 blue:0.9 alpha:1.0].CGColor,
        (id)[UIColor whiteColor].CGColor
    ];
    self.gradientLayer.startPoint = CGPointMake(0.5, 0);
    self.gradientLayer.endPoint = CGPointMake(0.5, 1);
    self.gradientLayer.cornerRadius = 16;
    [self.cardView.layer insertSublayer:self.gradientLayer atIndex:0];
    
    // 标题 “实物券码”
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"实物券码";
    self.titleLabel.font = GCFont_Bold(20);
    self.titleLabel.textColor = [UIColor colorWithHexString:@"#272727"];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.cardView addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView).offset(24);
        make.left.right.equalTo(self.cardView);
    }];
    
    // 券码
    self.codeLabel = [[UILabel alloc] init];
    self.codeLabel.font = GCFont_Bold(20);
    self.codeLabel.numberOfLines = 0;
    self.codeLabel.textColor = [UIColor colorWithHexString:@"#272727"];
    self.codeLabel.textAlignment = NSTextAlignmentCenter;
    [self.cardView addSubview:self.codeLabel];
    
    [self.codeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.cardView);
        make.centerY.equalTo(self.cardView).offset(-10);;
        make.left.equalTo(self.cardView).offset(20);
        make.height.mas_equalTo(200);
        make.right.equalTo(self.cardView).offset(-20);
    }];
    
    // 复制按钮
    self.codeCopyButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.codeCopyButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
    self.codeCopyButton.layer.cornerRadius = 22;
    [self.codeCopyButton setTitle:@"点击复制" forState:UIControlStateNormal];
    [self.codeCopyButton setTitleColor:[UIColor colorWithHexString:@"#272727"] forState:UIControlStateNormal];
    self.codeCopyButton.titleLabel.font = GCFont_Medium(16);
    [self.codeCopyButton addTarget:self action:@selector(codeCopyButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.codeCopyButton];
    
    [self.codeCopyButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.cardView).offset(40);
        make.right.equalTo(self.cardView).offset(-40);
        make.bottom.equalTo(self.cardView).offset(-32);
        make.height.mas_equalTo(44);
    }];
    
    // 关闭按钮（使用与 GCshitiPicView 相同资源）
    self.closeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.closeButton setBackgroundImage:[GCGiftModuleService imageNamed:@"gift_shiti_toast_close"] forState:UIControlStateNormal];
    [self.closeButton addTarget:self action:@selector(closeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.closeButton];
    
    [self.closeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView.mas_bottom).offset(16);
        make.centerX.equalTo(self);
        make.width.height.mas_equalTo(40);
    }];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    if (self.gradientLayer && self.cardView) {
        [self.cardView layoutIfNeeded];
        self.gradientLayer.frame = self.cardView.bounds;
    }
}

- (void)setModel:(GCShiwuGiftModel *)model {
    _model = model;
    NSString *code = model.remark ?: @"";
    self.codeLabel.text = code.length > 0 ? code : @"暂无券码";
    self.codeCopyButton.enabled = code.length > 0;
    self.codeCopyButton.alpha = code.length > 0 ? 1.0 : 0.6;
}

- (void)showInView:(UIView *)superView {
    if (self.superview) {
        [self removeFromSuperview];
    }
    
    self.frame = superView.bounds;
    [superView addSubview:self];
    
    [self.cardView layoutIfNeeded];
    self.gradientLayer.frame = self.cardView.bounds;
    
    self.cardView.transform = CGAffineTransformMakeScale(0.8, 0.8);
    self.cardView.alpha = 0;
    self.overlayView.alpha = 0;
    self.closeButton.alpha = 0;
    
    [UIView animateWithDuration:0.25 animations:^{
        self.cardView.transform = CGAffineTransformIdentity;
        self.cardView.alpha = 1.0;
        self.overlayView.alpha = 1.0;
        self.closeButton.alpha = 1.0;
    }];
}

- (void)dismiss {
    [UIView animateWithDuration:0.25 animations:^{
        self.cardView.transform = CGAffineTransformMakeScale(0.8, 0.8);
        self.cardView.alpha = 0;
        self.overlayView.alpha = 0;
        self.closeButton.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

#pragma mark - Actions

- (void)overlayTapped:(UITapGestureRecognizer *)gesture {
    [self dismiss];
}

- (void)closeButtonTapped:(UIButton *)sender {
    [self dismiss];
}

- (void)codeCopyButtonTapped:(UIButton *)sender {
    if (self.model.remark.length <= 0) {
        return;
    }
    UIPasteboard *pasteboard = [UIPasteboard generalPasteboard];
    pasteboard.string = self.model.remark;
    MWToast.showMsg(@"已复制到剪贴板");
}

@end


