//
//  GCShitiGiftSentTostView.m
//  GCGift
//
//  Created by twksky on 2025/11/10.
//

#import "GCShitiGiftSentTostView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "MWCache+Disk.h"
#import "MWCache+Memory.h"
#import "GCUserModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCDataUtils_MY7.h"

@interface GCShitiGiftSentTostView ()

/// 半透明背景遮罩
@property (nonatomic, strong) UIView *overlayView;

/// 主卡片容器
@property (nonatomic, strong) UIView *cardView;

/// 标题标签
@property (nonatomic, strong) UILabel *titleLabel;

/// 礼品显示区域背景
@property (nonatomic, strong) UIImageView *giftBackgroundImageView;

/// 礼品类型标签
@property (nonatomic, strong) UILabel *giftTypeLabel;

/// 礼品图片
@property (nonatomic, strong) UIImageView *giftImageView;

/// 价格图标
@property (nonatomic, strong) UIImageView *coinImageView;

/// 价格标签
@property (nonatomic, strong) UILabel *priceLabel;

/// 送出礼物祝福标题
@property (nonatomic, strong) UILabel *blessingTitleLabel;

/// 消息输入框
@property (nonatomic, strong) UITextField *messageTextField;

/// 刷新消息按钮
@property (nonatomic, strong) UIButton *refreshButton;

/// 确认赠送按钮
@property (nonatomic, strong) UIButton *confirmButton;

/// 免责声明标签
@property (nonatomic, strong) UILabel *disclaimerLabel;

/// 关闭按钮
@property (nonatomic, strong) UIButton *closeButton;

@end

@implementation GCShitiGiftSentTostView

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
    self.cardView.backgroundColor = [UIColor clearColor];
    self.cardView.layer.cornerRadius = 16;
    self.cardView.clipsToBounds = YES;
    [self addSubview:self.cardView];
    
    [self.cardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.centerY.equalTo(self).offset(-30);
        make.width.mas_equalTo(360);
        make.height.mas_equalTo(508);
    }];
    
    // 标题"心意直达"
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"心意直达";
    self.titleLabel.font = GCFont_Bold(24);
    self.titleLabel.textColor = [UIColor colorWithHexString:@"#FFE49B"];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.cardView addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView).offset(18);
        make.centerX.equalTo(self.cardView);
    }];
    
    // 礼品显示区域背景
    self.giftBackgroundImageView = [[UIImageView alloc] init];
    self.giftBackgroundImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_toast_bg"];
    self.giftBackgroundImageView.contentMode = UIViewContentModeScaleToFill;
    self.giftBackgroundImageView.clipsToBounds = YES;
    self.giftBackgroundImageView.layer.cornerRadius = 12;
    [self.cardView addSubview:self.giftBackgroundImageView];
    
    [self.giftBackgroundImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView).offset(0);
        make.left.equalTo(self.cardView).offset(0);
        make.right.equalTo(self.cardView).offset(0);
        make.bottom.equalTo(self.cardView).offset(0);
    }];
    
    // 礼品类型标签
    self.giftTypeLabel = [[UILabel alloc] init];
    self.giftTypeLabel.text = @"奶茶券";
    self.giftTypeLabel.font = GCFont_Medium(18);
    self.giftTypeLabel.textColor = [UIColor blackColor];
    self.giftTypeLabel.textAlignment = NSTextAlignmentCenter;
    [self.giftBackgroundImageView addSubview:self.giftTypeLabel];
    
    [self.giftTypeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.giftBackgroundImageView).offset(75);
        make.left.equalTo(self.giftBackgroundImageView).offset(16);
        make.right.equalTo(self.giftBackgroundImageView).offset(-16);
    }];
    
    // 礼品图片
    self.giftImageView = [[UIImageView alloc] init];
    self.giftImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.giftImageView.clipsToBounds = YES;
    [self.giftBackgroundImageView addSubview:self.giftImageView];
    
    [self.giftImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.giftBackgroundImageView);
//        make.centerY.equalTo(self.giftBackgroundImageView).offset(-10);
        make.top.equalTo(self.giftTypeLabel.mas_bottom).offset(12);;
        make.width.mas_equalTo(120);
        make.height.mas_equalTo(120);
    }];
    
    // 价格图标
    self.coinImageView = [[UIImageView alloc] init];
    self.coinImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_toast_coin"];
    self.coinImageView.contentMode = UIViewContentModeScaleAspectFit;
    [self.giftBackgroundImageView addSubview:self.coinImageView];
    
    [self.coinImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.giftBackgroundImageView).offset(-15);
        make.top.equalTo(self.giftImageView.mas_bottom).offset(4);
        make.width.height.mas_equalTo(20);
    }];
    
    // 价格标签
    self.priceLabel = [[UILabel alloc] init];
    self.priceLabel.text = @"888";
    self.priceLabel.font = GCFont_Medium(14);
    self.priceLabel.textColor = [UIColor colorWithHexString:@"#676767"];
    [self.giftBackgroundImageView addSubview:self.priceLabel];

    [self.priceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.coinImageView.mas_right).offset(4);
        make.top.equalTo(self.giftImageView.mas_bottom).offset(4);
    }];
    
    // 送出礼物祝福标题
    self.blessingTitleLabel = [[UILabel alloc] init];
    self.blessingTitleLabel.text = @"送出礼物祝福";
    self.blessingTitleLabel.font = GCFont_Medium(16);
    self.blessingTitleLabel.textColor = [UIColor blackColor];
    [self.giftBackgroundImageView addSubview:self.blessingTitleLabel];
    
    [self.blessingTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.priceLabel.mas_bottom).offset(20);
        make.left.equalTo(self.cardView).offset(44);
    }];
    
    // 消息输入框容器
    UIView *messageContainerView = [[UIView alloc] init];
    messageContainerView.backgroundColor = [UIColor colorWithRed:0.95 green:0.95 blue:0.95 alpha:1.0];
    messageContainerView.layer.cornerRadius = 8;
    messageContainerView.layer.borderWidth = 1.0;
    messageContainerView.layer.borderColor = [UIColor colorWithRed:0.9 green:0.9 blue:0.9 alpha:1.0].CGColor;
    [self.giftBackgroundImageView addSubview:messageContainerView];
    
    [messageContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.blessingTitleLabel.mas_bottom).offset(12);
        make.left.equalTo(self.giftBackgroundImageView).offset(44);
        make.right.equalTo(self.giftBackgroundImageView).offset(-44);
        make.height.mas_equalTo(54);
    }];
    
    // 消息输入框
    self.messageTextField = [[UITextField alloc] init];
    self.messageTextField.placeholder = @"想要把你捧在手心里~";
    self.messageTextField.font = GCFont_Regular(14);
    self.messageTextField.textColor = [UIColor blackColor];
    self.messageTextField.backgroundColor = [UIColor clearColor];
    self.messageTextField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 0)];
    self.messageTextField.enabled = YES;
//    self.messageTextField.userInteractionEnabled = NO; // 禁用交互，避免拦截按钮的触摸事件
    self.messageTextField.leftViewMode = UITextFieldViewModeAlways;
    [self.cardView addSubview:self.messageTextField];
    
    [self.messageTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(messageContainerView).offset(8);
        make.right.equalTo(messageContainerView).offset(-54);
        make.top.bottom.equalTo(messageContainerView);
    }];
    
    // 刷新消息按钮
    self.refreshButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.refreshButton setImage:[GCGiftModuleService imageNamed:@"gift_shiti_toast_fresh"] forState:UIControlStateNormal];
    self.refreshButton.userInteractionEnabled = YES;
    [self.refreshButton addTarget:self action:@selector(refreshButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.refreshButton];
    
    [self.refreshButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(messageContainerView.mas_top).offset((54-28)/2);
        make.right.equalTo(messageContainerView.mas_right).offset(-10);
        make.width.height.mas_equalTo(28);
    }];
    
    // 确保按钮在 textField 之上，并且可以接收触摸事件
    [messageContainerView bringSubviewToFront:self.refreshButton];
    
    // 确认赠送按钮
    self.confirmButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.confirmButton.backgroundColor = [UIColor colorWithRed:1.0 green:0.8 blue:0.0 alpha:1.0];
    self.confirmButton.layer.cornerRadius = 22;
    [self.confirmButton setTitle:@"确认赠送" forState:UIControlStateNormal];
    [self.confirmButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.confirmButton.titleLabel.font = GCFont_Medium(16);
    [self.confirmButton addTarget:self action:@selector(confirmButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.confirmButton];
    
    [self.confirmButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(messageContainerView.mas_bottom).offset(12);
        make.left.equalTo(self.cardView).offset(44);
        make.right.equalTo(self.cardView).offset(-44);
        make.height.mas_equalTo(44);
    }];
    
    // 免责声明标签
    self.disclaimerLabel = [[UILabel alloc] init];
    self.disclaimerLabel.text = @"对方可联系客服领取实物";
    self.disclaimerLabel.font = GCFont_Regular(11);
    self.disclaimerLabel.textColor = [UIColor colorWithHexString:@"#B3B3B3"];;
    self.disclaimerLabel.textAlignment = NSTextAlignmentCenter;
    [self.cardView addSubview:self.disclaimerLabel];
    
    [self.disclaimerLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.confirmButton.mas_bottom).offset(6);
        make.left.right.equalTo(self.cardView);
    }];
    
    // 关闭按钮
    self.closeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.closeButton setImage:[GCGiftModuleService imageNamed:@"gift_shiti_toast_close"] forState:UIControlStateNormal];
    [self.closeButton addTarget:self action:@selector(closeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.closeButton];
    
    [self.closeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.cardView.mas_bottom).offset(-10);
        make.centerX.equalTo(self);
        make.width.height.mas_equalTo(40);
    }];
}

#pragma mark - Public Methods

- (void)showInView:(UIView *)superView {
    if (self.superview) {
        [self removeFromSuperview];
    }
    
    self.frame = superView.bounds;
    [superView addSubview:self];
    
    // 初始状态：卡片缩放为0，透明度为0
    self.cardView.transform = CGAffineTransformMakeScale(0.8, 0.8);
    self.cardView.alpha = 0;
    self.overlayView.alpha = 0;
    self.closeButton.alpha = 0;
    
    // 动画显示
    [UIView animateWithDuration:0.3 animations:^{
        self.cardView.transform = CGAffineTransformIdentity;
        self.cardView.alpha = 1.0;
        self.overlayView.alpha = 1.0;
        self.closeButton.alpha = 1.0;
    }];
}

- (void)dismiss {
    [UIView animateWithDuration:0.3 animations:^{
        self.cardView.transform = CGAffineTransformMakeScale(0.8, 0.8);
        self.cardView.alpha = 0;
        self.overlayView.alpha = 0;
        self.closeButton.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

-(void)setModel:(GCGiftModel *)model{
    _model = model;
    
    if (self.greeting.count > 0) {
        self.cccc = 0;
        [self configureWithGiftName:model.name giftImageUrl:model.staticSrc price:model.coin defaultMessage:self.greeting[self.cccc]];
    }else{
        [self configureWithGiftName:model.name giftImageUrl:model.staticSrc price:model.coin defaultMessage:@""];
    }
    
}

- (void)configureWithGiftName:(NSString *)giftName
                  giftImageUrl:(NSString *)giftImageUrl
                         price:(CGFloat)price
                 defaultMessage:(NSString *)defaultMessage {
    
    // 设置礼品名称
    if (giftName && giftName.length > 0) {
        self.giftTypeLabel.text = giftName;
    }
    
    // 设置礼品图片
    if (giftImageUrl && giftImageUrl.length > 0) {
        [self.giftImageView sd_setImageWithURL:[NSURL URLWithString:[giftImageUrl gc_imageUrlWithQuality:40]] 
                              placeholderImage:PlaceholderImage_Default];
    } else {
        self.giftImageView.image = PlaceholderImage_Default;
    }
    
    // 设置价格
    if (price > 0) {
        self.priceLabel.text = [NSString stringWithFormat:@"%.0f", price/100];
    }
    
    // 设置默认消息
    if (defaultMessage && defaultMessage.length > 0) {
        self.messageTextField.text = defaultMessage;
        self.model.greeting = self.messageTextField.text;
    } else {
        self.messageTextField.text = @"";
        self.model.greeting = self.messageTextField.text;
    }
}

- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    [self endEditing:YES];
}

#pragma mark - Actions

- (void)overlayTapped:(UITapGestureRecognizer *)gesture {
    [self dismiss];
}

- (void)closeButtonTapped:(UIButton *)sender {
    [self dismiss];
}

- (void)refreshButtonTapped:(UIButton *)sender {
    self.cccc++;
    if (self.greeting.count>0) {
        self.messageTextField.text = self.greeting[self.cccc%self.greeting.count];
        self.model.greeting = self.messageTextField.text;
    }
    
}

- (void)confirmButtonTapped:(UIButton *)sender {
    
    self.model.greeting = self.messageTextField.text;
    
    if (self.okBlock) {
        self.okBlock();
    }
    
    [self dismiss];
}

@end
