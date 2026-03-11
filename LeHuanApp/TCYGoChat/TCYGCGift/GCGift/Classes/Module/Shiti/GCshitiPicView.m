//
//  GCshitiPicView.m
//  GCGift
//
//  Created by twksky on 2025/11/11.
//

#import "GCshitiPicView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "TZImagePickerController.h"
#import "QX9_GCFileTool_MY7.h"
#import "TCYGCApi.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "MWCache+Disk.h"
#import "MWCache+Memory.h"
#import "GCUserModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCDataUtils_MY7.h"

@interface GCshitiPicView ()

/// 半透明背景遮罩
@property (nonatomic, strong) UIView *overlayView;

/// 主卡片容器
@property (nonatomic, strong) UIView *cardView;

/// 渐变背景层
@property (nonatomic, strong) CAGradientLayer *gradientLayer;

/// 标题标签
@property (nonatomic, strong) UILabel *titleLabel;

/// 说明文字标签
@property (nonatomic, strong) UILabel *descriptionLabel;

/// Ps提示标签
@property (nonatomic, strong) UILabel *psLabel;

/// 返图示例标题
@property (nonatomic, strong) UILabel *exampleTitleLabel;

/// 示例图片容器
@property (nonatomic, strong) UIView *exampleContainerView;

/// 您收到的示例图片
@property (nonatomic, strong) UIImageView *receivedExampleImageView;

/// 您收到的标签
@property (nonatomic, strong) UILabel *receivedLabel;

/// 您上传的示例图片
@property (nonatomic, strong) UIImageView *uploadedExampleImageView;

/// 您上传的标签
@property (nonatomic, strong) UILabel *uploadedLabel;

/// 上传图片按钮
@property (nonatomic, strong) UIButton *uploadButton;

/// 联系人工客服按钮
@property (nonatomic, strong) UIButton *contactServiceButton;

/// 非必传标签（图片）
@property (nonatomic, strong) UIImageView *optionalLabel;

/// 关闭按钮
@property (nonatomic, strong) UIButton *closeButton;

@end

@implementation GCshitiPicView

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
        make.centerY.equalTo(self).offset(-30);
        make.width.mas_equalTo(300);
        make.height.mas_greaterThanOrEqualTo(450); // 增加最小高度以确保内容完整显示
    }];
    
    // 添加黄色渐变背景（从上到下：黄色到白色）
    self.gradientLayer = [CAGradientLayer layer];
    self.gradientLayer.colors = @[
        (id)[UIColor colorWithRed:1.0 green:0.98 blue:0.9 alpha:1.0].CGColor, // 黄色
        (id)[UIColor whiteColor].CGColor // 白色
    ];
    self.gradientLayer.startPoint = CGPointMake(0.5, 0);
    self.gradientLayer.endPoint = CGPointMake(0.5, 1);
    self.gradientLayer.cornerRadius = 16;
    [self.cardView.layer insertSublayer:self.gradientLayer atIndex:0];
    
    // 标题"领取实物券"
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"领取实物券";
    self.titleLabel.font = GCFont_Bold(16);
    self.titleLabel.textColor = [UIColor blackColor];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.cardView addSubview:self.titleLabel];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView).offset(20);
        make.left.right.equalTo(self.cardView);
    }];
    
    // 说明文字（需要高亮"礼物券"、"礼物"、"品类相符"）
    self.descriptionLabel = [[UILabel alloc] init];
    NSString *descriptionText = @"联系人工客服填写表单后,等待审核通过后,凭码至线下领取实物\n当您收到赠送的礼物券并兑换实物后,晒一下您和礼物的美照向对方表达感谢吧~";
    NSMutableAttributedString *descriptionAttr = [[NSMutableAttributedString alloc] initWithString:descriptionText];
    [descriptionAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#272727"] range:NSMakeRange(0, descriptionText.length)];
    [descriptionAttr addAttribute:NSFontAttributeName value:GCFont_Regular(14) range:NSMakeRange(0, descriptionText.length)];
    // 设置行高
    NSMutableParagraphStyle *paragraphStyle = [[NSMutableParagraphStyle alloc] init];
    paragraphStyle.lineSpacing = 4;
    [descriptionAttr addAttribute:NSParagraphStyleAttributeName value:paragraphStyle range:NSMakeRange(0, descriptionText.length)];
    
    // 高亮"礼物券"
    NSRange giftVoucherRange = [descriptionText rangeOfString:@"礼物券"];
    if (giftVoucherRange.location != NSNotFound) {
        [descriptionAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#EC8632"] range:giftVoucherRange];
    }
    
    // 高亮"礼物"（出现两次）
    NSRange range1 = [descriptionText rangeOfString:@"礼物"];
    if (range1.location != NSNotFound) {
        [descriptionAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#EC8632"] range:range1];
    }
    NSRange range2 = [descriptionText rangeOfString:@"礼物" options:0 range:NSMakeRange(range1.location + range1.length, descriptionText.length - range1.location - range1.length)];
    if (range2.location != NSNotFound) {
        [descriptionAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#EC8632"] range:range2];
    }
    
    self.descriptionLabel.attributedText = descriptionAttr;
    self.descriptionLabel.numberOfLines = 0;
    self.descriptionLabel.textAlignment = NSTextAlignmentLeft;
    [self.cardView addSubview:self.descriptionLabel];
    
    [self.descriptionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(12);
        make.left.equalTo(self.cardView).offset(20);
        make.right.equalTo(self.cardView).offset(-20);
    }];
    
    // Ps提示（需要高亮"礼物"和"品类相符"）
    self.psLabel = [[UILabel alloc] init];
    NSString *psText = @"Ps:请确保上传图片的礼物与所赠礼物品类相符,审核通过后,会自动把美照发送给对方哦~";
    NSMutableAttributedString *psAttr = [[NSMutableAttributedString alloc] initWithString:psText];
    [psAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#272727"] range:NSMakeRange(0, psText.length)];
    [psAttr addAttribute:NSFontAttributeName value:GCFont_Regular(14) range:NSMakeRange(0, psText.length)];
    // 设置行高
    NSMutableParagraphStyle *psParagraphStyle = [[NSMutableParagraphStyle alloc] init];
    psParagraphStyle.lineSpacing = 4;
    [psAttr addAttribute:NSParagraphStyleAttributeName value:psParagraphStyle range:NSMakeRange(0, psText.length)];
    
    // 高亮"礼物"（出现两次）
    NSRange psRange1 = [psText rangeOfString:@"礼物"];
    if (psRange1.location != NSNotFound) {
        [psAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#EC8632"] range:psRange1];
    }
    NSRange psRange2 = [psText rangeOfString:@"礼物" options:0 range:NSMakeRange(psRange1.location + psRange1.length, psText.length - psRange1.location - psRange1.length)];
    if (psRange2.location != NSNotFound) {
        [psAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#EC8632"] range:psRange2];
    }
    
    // 高亮"品类相符"
    NSRange matchRange = [psText rangeOfString:@"品类相符"];
    if (matchRange.location != NSNotFound) {
        [psAttr addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"#EC8632"] range:matchRange];
    }
    
    self.psLabel.attributedText = psAttr;
    self.psLabel.numberOfLines = 0;
    self.psLabel.textAlignment = NSTextAlignmentLeft;
    [self.cardView addSubview:self.psLabel];
    
    [self.psLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.descriptionLabel.mas_bottom).offset(10);
        make.left.equalTo(self.cardView).offset(20);
        make.right.equalTo(self.cardView).offset(-20);
    }];
    
    // 返图示例标题
    self.exampleTitleLabel = [[UILabel alloc] init];
    self.exampleTitleLabel.text = @"返图示例";
    self.exampleTitleLabel.font = GCFont_Medium(14);
    self.exampleTitleLabel.textColor = [UIColor colorWithHexString:@"#272727"];
    self.exampleTitleLabel.hidden = NO; // 确保可见
    [self.cardView addSubview:self.exampleTitleLabel];
    
    [self.exampleTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.psLabel.mas_bottom).offset(16);
        make.left.equalTo(self.cardView).offset(20);
    }];
    
    // 示例图片容器
    self.exampleContainerView = [[UIView alloc] init];
    [self.cardView addSubview:self.exampleContainerView];
    
    [self.exampleContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.exampleTitleLabel.mas_bottom).offset(10);
        make.left.equalTo(self.cardView).offset(20);
        make.right.equalTo(self.cardView).offset(-20);
        make.height.mas_equalTo(100); // 减小高度
    }];
    
    // 您收到的示例图片容器
    UIView *receivedContainer = [[UIView alloc] init];
    [self.exampleContainerView addSubview:receivedContainer];
    
    [receivedContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(self.exampleContainerView);
        make.width.equalTo(self.exampleContainerView).multipliedBy(0.48);
    }];
    
    // 您上传的示例图片容器
    UIView *uploadedContainer = [[UIView alloc] init];
    [self.exampleContainerView addSubview:uploadedContainer];
    
    [uploadedContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.bottom.equalTo(self.exampleContainerView);
        make.width.equalTo(self.exampleContainerView).multipliedBy(0.48);
        make.left.equalTo(receivedContainer.mas_right).offset(5); // 缩短间隙10像素（设置较小的间距）
    }];
    
    // 您收到的示例图片（正方形）
    self.receivedExampleImageView = [[UIImageView alloc] init];
    self.receivedExampleImageView.backgroundColor = [UIColor colorWithHexString:@"#F5F5F5"];
    self.receivedExampleImageView.contentMode = UIViewContentModeScaleAspectFit; // 改为ScaleAspectFit，保持图片比例
    self.receivedExampleImageView.clipsToBounds = YES;
    self.receivedExampleImageView.layer.cornerRadius = 8;
    self.receivedExampleImageView.layer.borderWidth = 1.0;
    self.receivedExampleImageView.layer.borderColor = [UIColor colorWithHexString:@"#E0E0E0"].CGColor;
    self.receivedExampleImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_pic1"];
    [receivedContainer addSubview:self.receivedExampleImageView];
    
    [self.receivedExampleImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(receivedContainer);
        make.top.equalTo(receivedContainer);
        make.width.mas_equalTo(80); // 设置宽度
        make.height.equalTo(self.receivedExampleImageView.mas_width); // 高度等于宽度，保持正方形
    }];
    
    // 您收到的标签
    self.receivedLabel = [[UILabel alloc] init];
    self.receivedLabel.text = @"您收到的";
    self.receivedLabel.font = GCFont_Regular(12);
    self.receivedLabel.textColor = [UIColor colorWithHexString:@"#666666"];
    self.receivedLabel.textAlignment = NSTextAlignmentCenter;
    [receivedContainer addSubview:self.receivedLabel];
    
    [self.receivedLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.receivedExampleImageView.mas_bottom).offset(8);
        make.left.right.equalTo(receivedContainer);
    }];
    
    
    // 您上传的示例图片（正方形）
    self.uploadedExampleImageView = [[UIImageView alloc] init];
    self.uploadedExampleImageView.backgroundColor = [UIColor colorWithHexString:@"#F5F5F5"];
    self.uploadedExampleImageView.contentMode = UIViewContentModeScaleAspectFit; // 改为ScaleAspectFit，保持图片比例
    self.uploadedExampleImageView.clipsToBounds = YES;
    self.uploadedExampleImageView.layer.cornerRadius = 8;
    self.uploadedExampleImageView.layer.borderWidth = 1.0;
    self.uploadedExampleImageView.layer.borderColor = [UIColor colorWithHexString:@"#E0E0E0"].CGColor;
    self.uploadedExampleImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_pic2"];
    [uploadedContainer addSubview:self.uploadedExampleImageView];
    
    [self.uploadedExampleImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(uploadedContainer);
        make.top.equalTo(uploadedContainer);
        make.width.mas_equalTo(80); // 设置宽度
        make.height.equalTo(self.uploadedExampleImageView.mas_width); // 高度等于宽度，保持正方形
    }];
    
    // 您上传的标签
    self.uploadedLabel = [[UILabel alloc] init];
    self.uploadedLabel.text = @"您上传的";
    self.uploadedLabel.font = GCFont_Regular(12);
    self.uploadedLabel.textColor = [UIColor colorWithHexString:@"#666666"];
    self.uploadedLabel.textAlignment = NSTextAlignmentCenter;
    [uploadedContainer addSubview:self.uploadedLabel];
    
    [self.uploadedLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.uploadedExampleImageView.mas_bottom).offset(8);
        make.left.right.equalTo(uploadedContainer);
    }];
    
    // 按钮容器
    UIView *buttonContainerView = [[UIView alloc] init];
    [self.cardView addSubview:buttonContainerView];
    
    [buttonContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.exampleContainerView.mas_bottom).offset(16);
        make.left.equalTo(self.cardView).offset(20);
        make.right.equalTo(self.cardView).offset(-20);
        make.height.mas_equalTo(60); // 增加高度以容纳标签和按钮
        make.bottom.lessThanOrEqualTo(self.cardView).offset(-16);
    }];
    
    // 上传图片按钮容器（左侧）
    UIView *uploadButtonContainer = [[UIView alloc] init];
    [buttonContainerView addSubview:uploadButtonContainer];
    
    [uploadButtonContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(buttonContainerView);
        make.top.equalTo(buttonContainerView).offset(16); // 为标签留出空间
        make.width.equalTo(buttonContainerView).multipliedBy(0.48);
        make.height.mas_equalTo(40);
    }];
    
    // 非必传标签（图片，在上传按钮上方）
    self.optionalLabel = [[UIImageView alloc] init];
    self.optionalLabel.image = [GCGiftModuleService imageNamed:@"feibichuan"];
    self.optionalLabel.contentMode = UIViewContentModeScaleAspectFit;
    [buttonContainerView addSubview:self.optionalLabel];
    
    [self.optionalLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(buttonContainerView).offset(4);
        make.right.equalTo(uploadButtonContainer);
        make.width.mas_equalTo(34);
        make.height.mas_equalTo(14);
    }];
    
    // 上传图片按钮（左侧，黄色背景#FBE500，Alpha 0.1，黄色边框）
    self.uploadButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.uploadButton.backgroundColor = [[UIColor colorWithHexString:@"#FBE500"] colorWithAlphaComponent:0.1];
    self.uploadButton.layer.cornerRadius = 20;
    self.uploadButton.layer.borderWidth = 1.0;
    self.uploadButton.layer.borderColor = [UIColor colorWithHexString:@"#FBE700"].CGColor;
    [self.uploadButton setTitle:@"上传图片" forState:UIControlStateNormal];
    [self.uploadButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.uploadButton.titleLabel.font = GCFont_Medium(14);
    [self.uploadButton addTarget:self action:@selector(uploadButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [uploadButtonContainer addSubview:self.uploadButton];
    
    [self.uploadButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(uploadButtonContainer);
    }];
    
    // 联系人工客服按钮（右侧，黄色背景）
    self.contactServiceButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.contactServiceButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
    self.contactServiceButton.layer.cornerRadius = 20;
    [self.contactServiceButton setTitle:@"联系人工客服" forState:UIControlStateNormal];
    [self.contactServiceButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.contactServiceButton.titleLabel.font = GCFont_Medium(14);
    [self.contactServiceButton addTarget:self action:@selector(contactServiceButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [buttonContainerView addSubview:self.contactServiceButton];
    
    [self.contactServiceButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(buttonContainerView);
        make.top.equalTo(buttonContainerView).offset(16); // 与上传按钮对齐
        make.width.equalTo(buttonContainerView).multipliedBy(0.48);
        make.height.mas_equalTo(40);
    }];
    
    // 关闭按钮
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

#pragma mark - Public Methods

- (void)setModel:(GCShiwuGiftModel *)model {
    if (_model != model) {
        _model = model;
        // 更新按钮状态
        if (self.uploadButton) {
            [self updateUploadButtonState];
        }
    }
}

- (void)showInView:(UIView *)superView {
    
    if (self.superview) {
        [self removeFromSuperview];
    }
    
    self.frame = superView.bounds;
    [superView addSubview:self];
    
    // 更新渐变层frame
    [self.cardView layoutIfNeeded];
    self.gradientLayer.frame = self.cardView.bounds;
    
    // 更新按钮状态
    [self updateUploadButtonState];
    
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

- (void)updateUploadButtonState {
    if (!self.model) {
        // 默认状态：上传图片
        [self setUploadButtonWithTitle:@"上传图片" 
                            titleColor:[UIColor colorWithHexString:@"#272727"]
                        backgroundColor:[[UIColor colorWithHexString:@"#FBE500"] colorWithAlphaComponent:0.1]
                           borderColor:[UIColor colorWithHexString:@"#FBE700"]
                              enabled:YES];
        return;
    }
    
    if (self.model.remark.length>0) {
        
        [self.contactServiceButton setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
        self.contactServiceButton.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
        self.contactServiceButton.enabled = NO;
    }else{
        
        [self.contactServiceButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        self.contactServiceButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
        self.contactServiceButton.enabled = YES;
    }
    
    NSInteger photoStatus = self.model.photoStatus;
    
    if (photoStatus == 1) {
        // 待审核：图片审核中
        [self setUploadButtonWithTitle:@"图片审核中" 
                            titleColor:[UIColor colorWithHexString:@"#CCCCCC"]
                        backgroundColor:[UIColor colorWithHexString:@"#F7F7F7"]
                           borderColor:nil
                              enabled:NO];
    } else if (photoStatus == 2) {
        // 已通过：图片审核通过
        [self setUploadButtonWithTitle:@"图片审核通过" 
                            titleColor:[UIColor colorWithHexString:@"#CCCCCC"]
                        backgroundColor:[UIColor colorWithHexString:@"#F7F7F7"]
                           borderColor:nil
                              enabled:NO];
    } else if (photoStatus == 3) {
        // 已拒绝：重新上传图片
        [self setUploadButtonWithTitle:@"重新上传图片" 
                            titleColor:[UIColor colorWithHexString:@"#272727"]
                        backgroundColor:[[UIColor colorWithHexString:@"#FBE500"] colorWithAlphaComponent:0.1]
                           borderColor:[UIColor colorWithHexString:@"#FBE700"]
                              enabled:YES];
    } else {
        // 默认状态：上传图片
        [self setUploadButtonWithTitle:@"上传图片" 
                            titleColor:[UIColor colorWithHexString:@"#272727"]
                        backgroundColor:[[UIColor colorWithHexString:@"#FBE500"] colorWithAlphaComponent:0.1]
                           borderColor:[UIColor colorWithHexString:@"#FBE700"]
                              enabled:YES];
    }
}

- (void)setUploadButtonWithTitle:(NSString *)title 
                       titleColor:(UIColor *)titleColor 
                  backgroundColor:(UIColor *)backgroundColor 
                     borderColor:(UIColor *)borderColor 
                         enabled:(BOOL)enabled {
    [self.uploadButton setTitle:title forState:UIControlStateNormal];
    [self.uploadButton setTitleColor:titleColor forState:UIControlStateNormal];
    self.uploadButton.backgroundColor = backgroundColor;
    self.uploadButton.enabled = enabled;
    
    if (borderColor) {
        self.uploadButton.layer.borderWidth = 1.0;
        self.uploadButton.layer.borderColor = borderColor.CGColor;
    } else {
        self.uploadButton.layer.borderWidth = 0;
        self.uploadButton.layer.borderColor = nil;
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    // 更新渐变层frame
    if (self.gradientLayer && self.cardView) {
        [self.cardView layoutIfNeeded];
        self.gradientLayer.frame = self.cardView.bounds;
    }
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

#pragma mark - Actions

- (void)overlayTapped:(UITapGestureRecognizer *)gesture {
    [self dismiss];
}

- (void)closeButtonTapped:(UIButton *)sender {
//    if (self.delegate && [self.delegate respondsToSelector:@selector(shitiPicViewDidTapClose:)]) {
//        [self.delegate shitiPicViewDidTapClose:self];
//    }
    [self dismiss];
}

- (void)uploadButtonTapped:(UIButton *)sender {
//    if (self.delegate && [self.delegate respondsToSelector:@selector(shitiPicViewDidTapUpload:)]) {
//        [self.delegate shitiPicViewDidTapUpload:self];
//    }
//    [self dismiss];
    
    NSInteger photoStatus = self.model.photoStatus;
    
    if (photoStatus == 1) {
        NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1),@"kind":@(1)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_up_img_click rtcExt:ext2 targetId:MWCache.user.userId];
    } else if (photoStatus == 2) {
        // 已通过：图片审核通过
        NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1),@"kind":@(1)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_up_img_click rtcExt:ext2 targetId:MWCache.user.userId];
    } else if (photoStatus == 3) {
        // 已拒绝：重新上传图片
        NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2),@"kind":@(1)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_up_img_click rtcExt:ext2 targetId:MWCache.user.userId];
    } else {
        NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1),@"kind":@(1)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_up_img_click rtcExt:ext2 targetId:MWCache.user.userId];
    }
    
    [self pickImage];
}

- (void)contactServiceButtonTapped:(UIButton *)sender {
    
    WeakSelf(self);
    NSDictionary * param = @{
        @"id":@(self.model.rId),
        @"kind":@(1)
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        
        NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service rtcExt:ext targetId:MWCache.user.userId];
        NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service_click rtcExt:ext2 targetId:MWCache.user.userId];
        [GCMineModuleService pushCustomerServiceViewControllerWithCode:response.data[@"code"]];
        [self dismiss];
        
    }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_exchangeRealGift)] SOCKET];
}

- (void)pickImage {
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowPreview = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.viewController presentViewController:imagePickerController animated:YES completion:nil];
    }];
    
}

#pragma mark - TZImagePickerControllerDelegate - 选择完相册
/// 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    // 请求上传头像
    [self requestUploadImage:photos.firstObject];
}

-(void)requestUploadImage:(UIImage *)image{
    WeakSelf(self);
    [self.api uploadIntroduceImage:image progress:^(float progress) {
        GCLog(@"%f",progress);
    } completion:^(NSString *url) {
        StrongSelf(self);
        if (url.length>0) {
            
            NSDictionary * param = @{
                @"id":@(self.model.rId),
                @"photo":url,
                @"kind":@(1)
            };
            [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    MWToast.showMsg(@"上传成功，审核通过后自动发送给对方，兑换请联系客服");
                    NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(3),@"status":@"成功"};
                    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_upload_pic rtcExt:ext targetId:MWCache.user.userId];
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_BackRealGiftPicture object:nil];
                    [self dismiss];
                }else{
                    MWToast.showMsg(@"上传失败，请联系客服");
                    NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(3),@"status":@"失败"};
                    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_upload_pic rtcExt:ext targetId:MWCache.user.userId];
                }
            }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_backRealGiftPicture)] SOCKET];
        
        }
        
    }];
}

@end
