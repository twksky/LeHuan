//
//  GCExchangeAgreementAlertView.m
//  GCMine
//
//  Created by Assistant on 2025/1/16.
//

#import "TCYGCExchangeAgreementAlertView.h"
#import <SDWebImage/SDWebImage.h>
#import <Masonry/Masonry.h>
#import <GCPublic/GCPublic.h>

@interface TCYGCExchangeAgreementAlertView ()

@property (nonatomic, strong) UIView *maskView;
@property (nonatomic, strong) UIView *alertView;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIImageView *agreementImageView;
@property (nonatomic, strong) UIButton *checkboxButton;
@property (nonatomic, strong) UILabel *checkboxLabel;
@property (nonatomic, strong) UIButton *confirmButton;

@property (nonatomic, copy) void(^completionBlock)(BOOL agreed);
@property (nonatomic, assign) BOOL isAgreed;

@end

@implementation TCYGCExchangeAgreementAlertView

+ (void)showWithImageUrl:(NSString *)imageUrl completion:(void(^)(BOOL agreed))completion {
    GCExchangeAgreementAlertView *alertView = [[GCExchangeAgreementAlertView alloc] init];
    alertView.completionBlock = completion;
    [alertView setupUI];
    [alertView loadAgreementImage:imageUrl];
    [alertView show];
}

- (instancetype)init {
    self = [super init];
    if (self) {
        self.frame = [UIScreen mainScreen].bounds;
        self.backgroundColor = [UIColor clearColor]; // 保持透明，让maskView提供背景
        self.isAgreed = NO;
    }
    return self;
}

- (void)setupUI {
    // 先添加到当前页面
    UIView *container = [GoChat currentVc].view;
    [container addSubview:self];
    [self mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(container);
    }];
    
    // 遮罩层
    self.maskView = [[UIView alloc] init];
    self.maskView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
    self.maskView.viewLevel = 0; // 设置viewLevel避免MWAlerter的addSubview问题
    [container addSubview:self.maskView];
    [self.maskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(container);
    }];

    // 弹窗主体
    self.alertView = [[UIView alloc] init];
    self.alertView.backgroundColor = [UIColor whiteColor];
    self.alertView.layer.cornerRadius = 12;
    self.alertView.layer.masksToBounds = YES;
    self.alertView.viewLevel = 1; // 设置viewLevel避免MWAlerter的addSubview问题
    [container addSubview:self.alertView];
    [self.alertView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(container);
        make.width.mas_equalTo(Screen_W - 60);
        make.height.mas_equalTo(500);
    }];
    
    // 标题
    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.text = @"提现须知协议";
    self.titleLabel.textColor = [UIColor colorWithHexString:@"#333333"];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.alertView addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.alertView).offset(20);
        make.left.right.equalTo(self.alertView).inset(20);
        make.height.mas_equalTo(25);
    }];
    
    // 滚动视图
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.showsVerticalScrollIndicator = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    [self.alertView addSubview:self.scrollView];
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(15);
        make.left.right.equalTo(self.alertView).inset(20);
        make.bottom.equalTo(self.alertView).offset(-100);
    }];
    
    // 协议图片
    self.agreementImageView = [[UIImageView alloc] init];
    self.agreementImageView.contentMode = UIViewContentModeScaleAspectFit; // 改为ScaleAspectFit保持比例
    self.agreementImageView.backgroundColor = [UIColor colorWithHexString:@"#F5F5F5"];
    [self.scrollView addSubview:self.agreementImageView];
    [self.agreementImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.scrollView);
        make.width.equalTo(self.scrollView);
        make.height.mas_equalTo(200); // 初始高度，加载图片后会根据比例调整
    }];
    
    // 复选框
    self.checkboxButton = [[UIButton alloc] init];
    // 创建自定义的复选框样式
    [self.checkboxButton setTitle:@"" forState:UIControlStateNormal];
    self.checkboxButton.backgroundColor = [UIColor whiteColor];
    self.checkboxButton.layer.borderWidth = 1.5;
    self.checkboxButton.layer.borderColor = [UIColor colorWithHexString:@"#FF6B9D"].CGColor;
    self.checkboxButton.layer.cornerRadius = 3;
    [self.checkboxButton addTarget:self action:@selector(checkboxTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.alertView addSubview:self.checkboxButton];
    [self.checkboxButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.alertView).offset(40);
        make.bottom.equalTo(self.alertView).offset(-76);
        make.width.height.mas_equalTo(14);
    }];
    
    // 复选框标签
    self.checkboxLabel = [[UILabel alloc] init];
    self.checkboxLabel.text = @"我已确认知晓并遵守提现须知协议";
    self.checkboxLabel.textColor = [UIColor colorWithHexString:@"#666666"];
    self.checkboxLabel.font = [UIFont systemFontOfSize:11];
    [self.alertView addSubview:self.checkboxLabel];
    [self.checkboxLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.checkboxButton.mas_right).offset(8);
        make.centerY.equalTo(self.checkboxButton);
        make.right.equalTo(self.alertView).offset(-20);
    }];
    
    // 确认按钮
    self.confirmButton = [[UIButton alloc] init];
    [self.confirmButton setTitle:@"已阅读协议,自愿签署" forState:UIControlStateNormal];
    [self.confirmButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.confirmButton.titleLabel.font = [UIFont boldSystemFontOfSize:16];
    self.confirmButton.backgroundColor = [UIColor colorWithHexString:@"#FF6B9D"];
    self.confirmButton.layer.cornerRadius = 8;
    self.confirmButton.enabled = NO;
    self.confirmButton.alpha = 0.5;
    [self.confirmButton addTarget:self action:@selector(confirmButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.alertView addSubview:self.confirmButton];
    [self.confirmButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.alertView).inset(20);
        make.bottom.equalTo(self.alertView).offset(-20);
        make.height.mas_equalTo(44);
    }];
    
    // 添加点击遮罩关闭手势
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(maskTapped)];
    [self.maskView addGestureRecognizer:tapGesture];
}

- (void)loadAgreementImage:(NSString *)imageUrl {
    if (!imageUrl || imageUrl.length == 0) {
        // 如果没有图片URL，显示默认文本
        UILabel *defaultLabel = [[UILabel alloc] init];
        defaultLabel.text = @"暂无协议内容";
        defaultLabel.textColor = [UIColor colorWithHexString:@"#999999"];
        defaultLabel.font = [UIFont systemFontOfSize:14];
        defaultLabel.textAlignment = NSTextAlignmentCenter;
        [self.scrollView addSubview:defaultLabel];
        [defaultLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.scrollView);
            make.width.equalTo(self.scrollView);
            make.height.mas_equalTo(50);
        }];
        return;
    }
    
    // 使用SDWebImage加载图片
    __weak typeof(self) weakSelf = self;
    [self.agreementImageView sd_setImageWithURL:[NSURL URLWithString:imageUrl] 
                              placeholderImage:nil 
                                       options:SDWebImageRetryFailed 
                                     completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (image) {
                // 计算图片显示尺寸 - 以scrollView的宽度为标准
                CGFloat scrollViewWidth = weakSelf.scrollView.frame.size.width;
                CGFloat imageWidth = scrollViewWidth; // 图片宽度等于scrollView宽度
                CGFloat imageHeight = image.size.height * (imageWidth / image.size.width); // 按比例计算高度
                
                // 更新图片约束 - 设置实际高度
                [weakSelf.agreementImageView mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.height.mas_equalTo(imageHeight);
                }];
                
                // 设置滚动视图内容大小 - 让scrollView可以滚动查看完整图片
                weakSelf.scrollView.contentSize = CGSizeMake(imageWidth, imageHeight);
                
                // 强制布局更新
                [weakSelf layoutIfNeeded];
            } else {
                // 加载失败，显示错误信息
                UILabel *errorLabel = [[UILabel alloc] init];
                errorLabel.text = @"协议图片加载失败";
                errorLabel.textColor = [UIColor colorWithHexString:@"#FF6B6B"];
                errorLabel.font = [UIFont systemFontOfSize:14];
                errorLabel.textAlignment = NSTextAlignmentCenter;
                [weakSelf.scrollView addSubview:errorLabel];
                [errorLabel mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.center.equalTo(weakSelf.scrollView);
                    make.width.equalTo(weakSelf.scrollView);
                    make.height.mas_equalTo(50);
                }];
            }
        });
    }];
}

- (void)show {
    // 视图已经在setupUI中添加到了当前页面，这里只需要显示动画
    // 动画显示
    self.alertView.transform = CGAffineTransformMakeScale(0.1, 0.1);
    self.alertView.alpha = 0;
    self.maskView.alpha = 0;
    
    [UIView animateWithDuration:0.3 animations:^{
        self.alertView.transform = CGAffineTransformIdentity;
        self.alertView.alpha = 1;
        self.maskView.alpha = 1;
    }];
}

- (void)dismiss {
    [UIView animateWithDuration:0.3 animations:^{
        self.alertView.transform = CGAffineTransformMakeScale(0.1, 0.1);
        self.alertView.alpha = 0;
        self.maskView.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        [self.maskView removeFromSuperview];
        [self.alertView removeFromSuperview];
    }];
}

- (void)checkboxTapped {
    self.isAgreed = !self.isAgreed;
    
    // 更新复选框样式
    if (self.isAgreed) {
        self.checkboxButton.backgroundColor = [UIColor colorWithHexString:@"#FF6B9D"];
        // 添加对勾
        UILabel *checkmark = [[UILabel alloc] init];
        checkmark.text = @"✓";
        checkmark.textColor = [UIColor whiteColor];
        checkmark.font = [UIFont boldSystemFontOfSize:14];
        checkmark.textAlignment = NSTextAlignmentCenter;
        checkmark.tag = 999; // 用于后续移除
        [self.checkboxButton addSubview:checkmark];
        [checkmark mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.equalTo(self.checkboxButton);
        }];
    } else {
        self.checkboxButton.backgroundColor = [UIColor whiteColor];
        // 移除对勾
        UIView *checkmark = [self.checkboxButton viewWithTag:999];
        [checkmark removeFromSuperview];
    }
    
    // 更新确认按钮状态
    self.confirmButton.enabled = self.isAgreed;
    self.confirmButton.alpha = self.isAgreed ? 1.0 : 0.5;
}

- (void)confirmButtonTapped {
    if (self.completionBlock) {
        self.completionBlock(self.isAgreed);
    }
    [self dismiss];
}

- (void)maskTapped {
    // 点击遮罩关闭弹窗
    [self dismiss];
}

@end
