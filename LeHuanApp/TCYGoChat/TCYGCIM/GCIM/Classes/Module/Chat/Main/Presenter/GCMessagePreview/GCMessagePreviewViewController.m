//
//  GCMessagePreviewViewController.m
//  GCIM
//
//  Created on 2024.
//
//  消息预览界面 - 点击屏幕可查看，5s后销毁

#import "GCMessagePreviewViewController.h"
#import <GCPublic/GCMessage.h>
#import <GCPublic/GCApi+Public.h>
#import "TCYGCApi.h"
#import "MWToast.h"
#import "NSObject+YYModel.h"
#import "TCYGCIMModuleService.h"
#import "TCYGCDatabase.h"
#import "GCDefines_Notification.h"
#import "QX9_GCDataUtils_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import <AVFoundation/AVFoundation.h>

// 导入 RyukieSwifty
// 使用模块导入（已启用 use_modular_headers!）
@import RyukieSwifty;

@interface GCMessagePreviewViewController ()

//@property (nonatomic, strong) GCMessage *model;
@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) UIButton *backButton;
@property (nonatomic, strong) UIView *contentCard;
@property (nonatomic, strong) CAGradientLayer *gradientLayer;
@property (nonatomic, strong) UIImageView *tapIndicatorImageView;
@property (nonatomic, strong) UILabel *instructionLabel;
@property (nonatomic, strong) UIImageView *bottomImageView;
@property (nonatomic, strong) ScreenShieldView *screenShieldView; // 防截图视图（iOS 13+）
@property (nonatomic, strong) UIView *countdownContainer;
@property (nonatomic, strong) UILabel *countdownLabel;
@property (nonatomic, strong) CAShapeLayer *countdownCircleLayer;
@property (nonatomic, strong) NSTimer *countdownTimer;
@property (nonatomic, strong) NSTimer *securityCheckTimer; // 安全检查定时器，定期检查应用状态
@property (nonatomic, assign) NSInteger countdown;
@property (nonatomic, assign) BOOL isShowingImage;
@property (nonatomic, assign) BOOL isActiveClose; // 是否主动关闭（用于埋点）
@property (nonatomic, assign) BOOL isScreenRecording; // 是否正在录屏
@property (nonatomic, strong) UIView *blackMaskView; // 黑色蒙版，用于防止截图（iOS 13 以下或备用方案）

@end

@implementation GCMessagePreviewViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    GCImagefenMessageContent *c = self.model.content;
    _countdown = c.second;
    if (_countdown<=0) {
        _countdown = 5;
    }
    _isShowingImage = NO;
    _isActiveClose = NO;
    _isScreenRecording = NO;
    [self setupUI];
    [self setupBottomImageView];
    [self setupCountdownLabel];
    
    // 创建返回按钮
    [self setupBackButton];
    
    // 创建黑色蒙版
    [self setupBlackMaskView];
    
    // 设置截图和录屏监听
    [self setupSecurityMonitoring];
    
    // 6304: 打开
    NSDictionary *ext = @{@"msgId":@(self.model.msgId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_view_open rtcExt:ext targetId:self.model.sender.userId];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    // 隐藏状态栏
    if ([self respondsToSelector:@selector(setNeedsStatusBarAppearanceUpdate)]) {
        [self setNeedsStatusBarAppearanceUpdate];
    }
}

- (BOOL)prefersStatusBarHidden {
    return YES;
}

- (void)setupUI {
    // 黑色背景
    self.view.backgroundColor = [UIColor blackColor];
    
    // 创建容器视图
    self.containerView = [[UIView alloc] init];
    self.containerView.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.containerView];
    
    [NSLayoutConstraint activateConstraints:@[
        [self.containerView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.containerView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.containerView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.containerView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
    
    // 创建中央内容卡片
    [self setupContentCard];
    
   
    
    // 添加点击手势到卡片
    UITapGestureRecognizer *cardTapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleCardTap:)];
    [self.contentCard addGestureRecognizer:cardTapGesture];
    self.contentCard.userInteractionEnabled = YES;
}

- (void)setupBackButton {
    self.backButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.backButton.translatesAutoresizingMaskIntoConstraints = NO;
    
    // 设置返回箭头图标（使用系统图标，你可以替换为自定义图片）
    UIImage *backImage = [UIImage systemImageNamed:@"chevron.left"];
    if (!backImage) {
        // 如果没有系统图标，创建一个简单的箭头
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(20, 20), NO, 0);
        CGContextRef context = UIGraphicsGetCurrentContext();
        CGContextSetStrokeColorWithColor(context, [UIColor whiteColor].CGColor);
        CGContextSetLineWidth(context, 2.0);
        CGContextMoveToPoint(context, 15, 5);
        CGContextAddLineToPoint(context, 5, 10);
        CGContextAddLineToPoint(context, 15, 15);
        CGContextStrokePath(context);
        backImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    }
    [self.backButton setImage:backImage forState:UIControlStateNormal];
    self.backButton.tintColor = [UIColor whiteColor];
    
    [self.backButton addTarget:self action:@selector(backButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.containerView addSubview:self.backButton];
    
    // 布局约束
    [NSLayoutConstraint activateConstraints:@[
        [self.backButton.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:16],
        [self.backButton.leadingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.leadingAnchor constant:16],
        [self.backButton.widthAnchor constraintEqualToConstant:44],
        [self.backButton.heightAnchor constraintEqualToConstant:44]
    ]];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    // 更新渐变层大小
    if (self.gradientLayer && self.contentCard) {
        self.gradientLayer.frame = self.contentCard.bounds;
    }
    
    // 更新圆圈初始大小
    if (self.countdownCircleLayer && !self.countdownCircleLayer.hidden) {
        [self updateCountdownUI];
    }
    
    // 确保视图层级正确：倒计时和返回按钮在最上层
    if (self.isShowingImage) {
        [self.containerView bringSubviewToFront:self.countdownContainer];
        [self.containerView bringSubviewToFront:self.backButton];
        // iOS 13+ 使用 ScreenShieldView，确保它在正确的位置
        if (@available(iOS 13.0, *)) {
            if (self.screenShieldView && !self.screenShieldView.hidden) {
                // ScreenShieldView 应该在图片之上，但倒计时和返回按钮在其之上
                [self.containerView bringSubviewToFront:self.screenShieldView];
                [self.containerView bringSubviewToFront:self.countdownContainer];
                [self.containerView bringSubviewToFront:self.backButton];
            }
        }
        // 黑色蒙版始终在最上层（即使隐藏），这样检测到截图时能立即覆盖
        [self.containerView bringSubviewToFront:self.blackMaskView];
    }
}

- (void)setupContentCard {
    // 创建中央卡片
    self.contentCard = [[UIView alloc] init];
    self.contentCard.translatesAutoresizingMaskIntoConstraints = NO;
    self.contentCard.layer.cornerRadius = 20;
    self.contentCard.layer.masksToBounds = YES;
    [self.containerView addSubview:self.contentCard];
    
    // 设置渐变背景
    self.gradientLayer = [CAGradientLayer layer];
    self.gradientLayer.colors = @[
        (id)[UIColor colorWithRed:0.7 green:0.5 blue:0.9 alpha:1.0].CGColor, // 浅紫色
        (id)[UIColor colorWithRed:0.5 green:0.7 blue:1.0 alpha:1.0].CGColor  // 浅蓝色
    ];
    self.gradientLayer.startPoint = CGPointMake(0, 0);
    self.gradientLayer.endPoint = CGPointMake(1, 1);
    [self.contentCard.layer insertSublayer:self.gradientLayer atIndex:0];
    
    // 布局约束
    [NSLayoutConstraint activateConstraints:@[
        [self.contentCard.centerXAnchor constraintEqualToAnchor:self.containerView.centerXAnchor],
        [self.contentCard.centerYAnchor constraintEqualToAnchor:self.containerView.centerYAnchor constant:-50],
        [self.contentCard.widthAnchor constraintEqualToConstant:300],
        [self.contentCard.heightAnchor constraintEqualToConstant:400]
    ]];
    
    // 创建交互指示器（图片资源由用户提供）
    [self setupTapIndicator];
    
    // 创建文字提示
    [self setupInstructionLabel];
}

- (void)setupTapIndicator {
    self.tapIndicatorImageView = [[UIImageView alloc] init];
    self.tapIndicatorImageView.translatesAutoresizingMaskIntoConstraints = NO;
    self.tapIndicatorImageView.contentMode = UIViewContentModeScaleAspectFit;
    // TODO: 用户需要提供图片资源
    self.tapIndicatorImageView.image = [GCIMModuleService imageNamed:@"im_chat_fen_look"];
    self.tapIndicatorImageView.backgroundColor = [UIColor clearColor];
    [self.contentCard addSubview:self.tapIndicatorImageView];
    
    // 布局约束
    [NSLayoutConstraint activateConstraints:@[
        [self.tapIndicatorImageView.centerXAnchor constraintEqualToAnchor:self.contentCard.centerXAnchor],
        [self.tapIndicatorImageView.centerYAnchor constraintEqualToAnchor:self.contentCard.centerYAnchor constant:-30],
        [self.tapIndicatorImageView.widthAnchor constraintEqualToConstant:120],
        [self.tapIndicatorImageView.heightAnchor constraintEqualToConstant:120]
    ]];
}

- (void)setupInstructionLabel {
    self.instructionLabel = [[UILabel alloc] init];
    self.instructionLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.instructionLabel.text = [NSString stringWithFormat:@"点击屏幕可查看，%lds后销毁",(long)_countdown];
    self.instructionLabel.textColor = [UIColor whiteColor];
    self.instructionLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    self.instructionLabel.textAlignment = NSTextAlignmentCenter;
    self.instructionLabel.numberOfLines = 0;
    [self.contentCard addSubview:self.instructionLabel];
    
    // 布局约束
    [NSLayoutConstraint activateConstraints:@[
        [self.instructionLabel.topAnchor constraintEqualToAnchor:self.tapIndicatorImageView.bottomAnchor constant:20],
        [self.instructionLabel.leadingAnchor constraintEqualToAnchor:self.contentCard.leadingAnchor constant:20],
        [self.instructionLabel.trailingAnchor constraintEqualToAnchor:self.contentCard.trailingAnchor constant:-20],
        [self.instructionLabel.centerXAnchor constraintEqualToAnchor:self.contentCard.centerXAnchor]
    ]];
}


#pragma mark - Actions

- (void)backButtonTapped:(UIButton *)sender {
    self.isActiveClose = YES; // 主动关闭
    [self.countdownTimer invalidate];
    self.countdownTimer = nil;
    [self popViewController];
}

- (void)dealloc {
    [self.countdownTimer invalidate];
    self.countdownTimer = nil;
    [self.securityCheckTimer invalidate];
    self.securityCheckTimer = nil;
    // 移除通知监听
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)setupBottomImageView {
    // iOS 13+ 使用 ScreenShieldView 防截图
    if (@available(iOS 13.0, *)) {
        // 创建防截图视图 - 使用 RyukieSwifty 的 ScreenShieldView
        self.screenShieldView = [ScreenShieldView createWithFrame:self.view.bounds];
        self.screenShieldView.translatesAutoresizingMaskIntoConstraints = NO;
        self.screenShieldView.hidden = YES;
        [self.containerView addSubview:self.screenShieldView];
        
        // 布局约束 - 填充整个屏幕
        [NSLayoutConstraint activateConstraints:@[
            [self.screenShieldView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
            [self.screenShieldView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
            [self.screenShieldView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
            [self.screenShieldView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
        ]];
        
        // 在 ScreenShieldView 中创建图片视图
        self.bottomImageView = [[UIImageView alloc] init];
        self.bottomImageView.translatesAutoresizingMaskIntoConstraints = NO;
        self.bottomImageView.contentMode = UIViewContentModeScaleAspectFit;
        self.bottomImageView.clipsToBounds = YES;
        self.bottomImageView.backgroundColor = [UIColor blackColor];
        self.bottomImageView.hidden = YES;
        [self.screenShieldView addSubview:self.bottomImageView];
        
        // 图片视图填充整个 ScreenShieldView
        [NSLayoutConstraint activateConstraints:@[
            [self.bottomImageView.topAnchor constraintEqualToAnchor:self.screenShieldView.topAnchor],
            [self.bottomImageView.leadingAnchor constraintEqualToAnchor:self.screenShieldView.leadingAnchor],
            [self.bottomImageView.trailingAnchor constraintEqualToAnchor:self.screenShieldView.trailingAnchor],
            [self.bottomImageView.bottomAnchor constraintEqualToAnchor:self.screenShieldView.bottomAnchor]
        ]];
    } else {
        // iOS 13 以下使用普通视图 + 黑色蒙版
        self.bottomImageView = [[UIImageView alloc] init];
        self.bottomImageView.translatesAutoresizingMaskIntoConstraints = NO;
        self.bottomImageView.contentMode = UIViewContentModeScaleAspectFit;
        self.bottomImageView.clipsToBounds = YES;
        self.bottomImageView.backgroundColor = [UIColor blackColor];
        self.bottomImageView.hidden = YES;
        [self.containerView addSubview:self.bottomImageView];
        
        // 布局约束 - 填充整个屏幕
        [NSLayoutConstraint activateConstraints:@[
            [self.bottomImageView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
            [self.bottomImageView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
            [self.bottomImageView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
            [self.bottomImageView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
        ]];
    }
}

- (void)setupBlackMaskView {
    // 创建黑色蒙版视图，用于防止截图
    // 正常情况下隐藏，在应用失去焦点或检测到截图时显示
    self.blackMaskView = [[UIView alloc] init];
    self.blackMaskView.translatesAutoresizingMaskIntoConstraints = NO;
    self.blackMaskView.backgroundColor = [UIColor blackColor];
    self.blackMaskView.hidden = YES;
    self.blackMaskView.userInteractionEnabled = NO; // 不需要交互，只是遮挡
    [self.containerView addSubview:self.blackMaskView];
    
    // 布局约束 - 填充整个屏幕
    [NSLayoutConstraint activateConstraints:@[
        [self.blackMaskView.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.blackMaskView.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.blackMaskView.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.blackMaskView.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
    
    // 确保黑色蒙版在所有视图之上，这样截图时只能截到黑色
    [self.containerView bringSubviewToFront:self.blackMaskView];
}

- (void)setupCountdownLabel {
    // 创建容器视图用于放置圆圈和文字
    self.countdownContainer = [[UIView alloc] init];
    self.countdownContainer.translatesAutoresizingMaskIntoConstraints = NO;
    self.countdownContainer.hidden = YES;
    [self.containerView addSubview:self.countdownContainer];
    
    // 布局约束 - 右上角
    [NSLayoutConstraint activateConstraints:@[
        [self.countdownContainer.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:16],
        [self.countdownContainer.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor constant:-16],
        [self.countdownContainer.widthAnchor constraintEqualToConstant:40],
        [self.countdownContainer.heightAnchor constraintEqualToConstant:40]
    ]];
    
    // 创建白色圆环图层（使用 stroke 而不是 fill）
    self.countdownCircleLayer = [CAShapeLayer layer];
    self.countdownCircleLayer.fillColor = [UIColor clearColor].CGColor; // 透明填充
    self.countdownCircleLayer.strokeColor = [UIColor whiteColor].CGColor; // 白色描边
    self.countdownCircleLayer.lineWidth = 3.0; // 圆环宽度（加宽）
    self.countdownCircleLayer.lineCap = kCALineCapRound; // 圆角端点
    self.countdownCircleLayer.hidden = YES;
    // 初始状态：满圆（strokeStart = 0.0, strokeEnd = 1.0）
    // 使用 strokeStart 从 0.0 增加到 1.0 来实现顺时针减少
    self.countdownCircleLayer.strokeStart = 0.0;
    self.countdownCircleLayer.strokeEnd = 1.0;
    [self.countdownContainer.layer addSublayer:self.countdownCircleLayer];
    
    // 创建倒计时文字标签
    self.countdownLabel = [[UILabel alloc] init];
    self.countdownLabel.translatesAutoresizingMaskIntoConstraints = NO;
    self.countdownLabel.text = @"5";
    self.countdownLabel.textColor = [UIColor whiteColor];
    self.countdownLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    self.countdownLabel.textAlignment = NSTextAlignmentCenter;
    self.countdownLabel.backgroundColor = [UIColor clearColor];
    self.countdownLabel.hidden = YES;
    [self.countdownContainer addSubview:self.countdownLabel];
    
    // 文字标签居中
    [NSLayoutConstraint activateConstraints:@[
        [self.countdownLabel.centerXAnchor constraintEqualToAnchor:self.countdownContainer.centerXAnchor],
        [self.countdownLabel.centerYAnchor constraintEqualToAnchor:self.countdownContainer.centerYAnchor],
        [self.countdownLabel.widthAnchor constraintEqualToConstant:40],
        [self.countdownLabel.heightAnchor constraintEqualToConstant:40]
    ]];
}

- (void)handleCardTap:(UITapGestureRecognizer *)gesture {
    if (self.isShowingImage) {
        return; // 已经显示图片，不再处理
    }
    
    // 检测设备是否在录像
    if ([self isDeviceRecording]) {
        MWToast.showMsg(@"设备正在录像，无法查看");
        return;
    }
    
    // 检测是否正在录屏
    if (self.isScreenRecording) {
        MWToast.showMsg(@"检测到屏幕录制，无法查看");
        return;
    }
    
    [[[[[self.api makeParameters:@{@"userId":@(self.model.sender.userId),@"msgId":@(self.model.msgId)}] makeReqOp:(GCReqOp_PicBurnAfterReadingSecret)] makeSuccessHandler:^(MWResponseModel *response) {
//        MsgId  int64
//        Secret string
        if (response.isSuccess) {
            GCMessage *msg = [GCMessage yy_modelWithJSON:response.data];
            
            if (msg.secret.length>0) {
                self.model.secret = msg.secret;
//                self.model.second = msg.second;
            }else{
                MWToast.showMsg(@"没钥匙");
                return;
            }
            // 隐藏卡片相关UI
            self.contentCard.hidden = YES;
//            self.backButton.hidden = YES;
            
            // 显示底部图片和倒计时
            self.bottomImageView.hidden = NO;
            if (@available(iOS 13.0, *)) {
                // iOS 13+ 使用 ScreenShieldView
                self.screenShieldView.hidden = NO;
            }
            self.countdownLabel.hidden = NO;
            self.countdownCircleLayer.hidden = NO;
            self.countdownContainer.hidden = NO;
            self.isShowingImage = YES;
            
            // 确保倒计时标签和返回按钮在最上层
            [self.containerView bringSubviewToFront:self.countdownContainer];
            [self.containerView bringSubviewToFront:self.backButton];
            
            // 6305: 开始查看
            NSDictionary *ext = @{@"msgId":@(self.model.msgId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_view_show rtcExt:ext targetId:self.model.sender.userId];
            
            // 加载并解密图片
            [self loadAndDecryptImage];
            
            // 开始倒计时
            [self startCountdown];
            
            // 开始安全检查定时器，定期检查应用状态
            [self startSecurityCheckTimer];
            
            GCMessage *oldmsg = [GCDatabase getMessageWithId:self.model.msgId];
            if ([oldmsg.content isKindOfClass:GCImagefenMessageContent.class]) {
                ((GCImagefenMessageContent *)oldmsg.content).remoteUrl = @"";
            }
            [GCDatabase updateMessage:oldmsg];
            
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsUpdateExpiredStatus object:oldmsg];
            
        }else{
            MWToast.showMsg(response.msg);
            GCMessage *oldmsg = [GCDatabase getMessageWithId:self.model.msgId];
            
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_NeedsUpdateExpiredStatus object:oldmsg];
        }
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        MWToast.showMsg(response.msg);
        
    }] SOCKET];
    
    
}

- (void)loadAndDecryptImage {
    
    GCImagefenMessageContent *c = self.model.content;
    
    if (!self.model || (c.remoteUrl.length<=0) || !self.model.secret) {
        MWToast.showMsg(@"⚠️ 缺少必要参数");
        NSLog(@"⚠️ 缺少必要参数：model.ext.avatar 或 model.secret");
        return;
    }
    
    // 使用密钥解密图片地址
    NSString *encryptedUrl = c.remoteUrl;
    NSString *secret = self.model.secret;
    
    // 调用解密方法获取图片
    UIImage *decryptedImage = [GCApi gc_deEncryptStringInternal:encryptedUrl secret:secret];
    
    if (decryptedImage) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.bottomImageView.image = decryptedImage;
        });
    } else {
        NSLog(@"⚠️ 图片解密失败或加载失败");
    }
}

- (void)startCountdown {
    
    [self updateCountdownUI];
    
    __weak typeof(self) weakSelf = self;
    self.countdownTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer * _Nonnull timer) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf) {
            [timer invalidate];
            return;
        }
        
        strongSelf.countdown--;
        dispatch_async(dispatch_get_main_queue(), ^{
            [strongSelf updateCountdownUI];
        });
        
        if (strongSelf.countdown <= 0) {
            [timer invalidate];
            strongSelf.countdownTimer = nil;
            // 停止安全检查定时器
            [strongSelf.securityCheckTimer invalidate];
            strongSelf.securityCheckTimer = nil;
            // 隐藏视图
            if (@available(iOS 13.0, *)) {
                strongSelf.screenShieldView.hidden = YES;
            }
            strongSelf.blackMaskView.hidden = YES;
            [strongSelf popViewController];
        }
    }];
}

- (void)updateCountdownUI {
    // 更新文字
    self.countdownLabel.text = [NSString stringWithFormat:@"%ld", (long)self.countdown];
    
    // 计算圆环进度：5秒时满圆（0.0），0秒时消失（1.0）
    // 使用 strokeStart 从 0.0 增加到 1.0 来实现顺时针减少
    GCImagefenMessageContent *c = self.model.content;
    CGFloat progress = 1.0 - (CGFloat)self.countdown / c.second; // 0.0 到 1.0
    
    // 容器中心点和半径
    CGFloat centerX = 20.0;
    CGFloat centerY = 20.0;
    CGFloat radius = 17.0; // 圆环半径（留出边距，因为线宽增加了）
    
    // 创建圆形路径（如果还没有创建）
    // 从顶部开始，顺时针绘制
    if (!self.countdownCircleLayer.path) {
        UIBezierPath *circlePath = [UIBezierPath bezierPathWithArcCenter:CGPointMake(centerX, centerY)
                                                                   radius:radius
                                                               startAngle:-M_PI_2  // 从顶部开始（-90度）
                                                                 endAngle:M_PI * 2 - M_PI_2  // 到顶部结束（270度）
                                                                clockwise:YES]; // 顺时针
        self.countdownCircleLayer.path = circlePath.CGPath;
    }
    
    // 更新圆环的 strokeStart（从 0.0 增加到 1.0，实现顺时针减少）
    CGFloat oldProgress = self.countdownCircleLayer.strokeStart;
    self.countdownCircleLayer.strokeStart = progress;
    
    // 添加平滑的动画
    CABasicAnimation *strokeAnimation = [CABasicAnimation animationWithKeyPath:@"strokeStart"];
    strokeAnimation.fromValue = @(oldProgress);
    strokeAnimation.toValue = @(progress);
    strokeAnimation.duration = 0.3;
    strokeAnimation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseOut];
    strokeAnimation.fillMode = kCAFillModeForwards;
    strokeAnimation.removedOnCompletion = NO;
    [self.countdownCircleLayer addAnimation:strokeAnimation forKey:@"strokeStartAnimation"];
}

- (void)popViewController {
    // 6306: 关闭
    NSDictionary *ext = @{@"msgId":@(self.model.msgId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"isSelf":@(self.isActiveClose ? 1 : 0)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_ephemeral_view_close rtcExt:ext targetId:self.model.sender.userId];
    
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - Security Monitoring

- (void)setupSecurityMonitoring {
    // 监听截图通知（虽然是在截图后触发，但可以用于关闭页面）
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleScreenshot:)
                                                 name:UIApplicationUserDidTakeScreenshotNotification
                                               object:nil];
    
    // 监听应用状态变化，当应用失去焦点时（可能是要截图），立即显示黑色蒙版
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleApplicationWillResignActive:)
                                                 name:UIApplicationWillResignActiveNotification
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleApplicationDidBecomeActive:)
                                                 name:UIApplicationDidBecomeActiveNotification
                                               object:nil];
    
    // 监听录屏通知（iOS 11+）
    if (@available(iOS 11.0, *)) {
        [[NSNotificationCenter defaultCenter] addObserver:self
                                                 selector:@selector(handleScreenRecording:)
                                                     name:UIScreenCapturedDidChangeNotification
                                                   object:nil];
        
        // 检查当前是否正在录屏
        self.isScreenRecording = [UIScreen mainScreen].isCaptured;
    }
}

- (void)startSecurityCheckTimer {
    // 停止之前的定时器
    if (self.securityCheckTimer) {
        [self.securityCheckTimer invalidate];
        self.securityCheckTimer = nil;
    }
    
    // 创建定时器，每0.1秒检查一次应用状态
    // 如果应用不在活跃状态，立即显示黑色蒙版
    __weak typeof(self) weakSelf = self;
    self.securityCheckTimer = [NSTimer scheduledTimerWithTimeInterval:0.1 repeats:YES block:^(NSTimer * _Nonnull timer) {
        __strong typeof(weakSelf) strongSelf = weakSelf;
        if (!strongSelf || !strongSelf.isShowingImage) {
            [timer invalidate];
            return;
        }
        
        // 检查应用状态
        UIApplicationState state = [UIApplication sharedApplication].applicationState;
        if (state != UIApplicationStateActive) {
            // 应用不在活跃状态，立即显示黑色蒙版
            dispatch_async(dispatch_get_main_queue(), ^{
                strongSelf.blackMaskView.hidden = NO;
                strongSelf.blackMaskView.alpha = 1.0;
            });
        }
    }];
}

- (void)handleApplicationWillResignActive:(NSNotification *)notification {
    // 应用失去焦点时（可能是要截图或切换应用），立即显示黑色蒙版
    // 这样即使截图，也只能截到黑色蒙版
    if (self.isShowingImage) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.blackMaskView.hidden = NO;
            self.blackMaskView.alpha = 1.0;
        });
    }
}

- (void)handleApplicationDidBecomeActive:(NSNotification *)notification {
    // 应用重新获得焦点时，隐藏黑色蒙版，恢复正常显示
    // 但需要延迟一点，确保截图已经完成
    if (self.isShowingImage) {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            // 再次检查应用状态，确保应用确实处于活跃状态
            if ([UIApplication sharedApplication].applicationState == UIApplicationStateActive) {
                self.blackMaskView.hidden = YES;
            }
        });
    }
}

- (void)handleScreenshot:(NSNotification *)notification {
    // 检测到截图，关闭界面
    // 注意：这个通知是在截图完成后才触发的，所以截图可能已经完成
    // 但通过监听应用状态变化和定时器检查，我们在应用失去焦点时已经显示了黑色蒙版
    dispatch_async(dispatch_get_main_queue(), ^{
        // 停止安全检查定时器
        [self.securityCheckTimer invalidate];
        self.securityCheckTimer = nil;
        
        // 确保黑色蒙版显示
        self.blackMaskView.hidden = NO;
        self.blackMaskView.alpha = 1.0;
        
        // 延迟一点时间再关闭
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            MWToast.showMsg(@"检测到截图，已关闭");
            [self.countdownTimer invalidate];
            self.countdownTimer = nil;
            [self popViewController];
        });
    });
}

- (void)handleScreenRecording:(NSNotification *)notification {
    if (@available(iOS 11.0, *)) {
        BOOL isCaptured = [UIScreen mainScreen].isCaptured;
        self.isScreenRecording = isCaptured;
        
        if (isCaptured) {
            // 检测到录屏，立即显示黑色蒙版并关闭界面
            dispatch_async(dispatch_get_main_queue(), ^{
                // 停止安全检查定时器
                [self.securityCheckTimer invalidate];
                self.securityCheckTimer = nil;
                
                // 立即显示黑色蒙版
                self.blackMaskView.hidden = NO;
                self.blackMaskView.alpha = 1.0;
                
                // 延迟一点时间再关闭，确保录屏只能录到黑色蒙版
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    MWToast.showMsg(@"检测到屏幕录制，已关闭");
                    [self.countdownTimer invalidate];
                    self.countdownTimer = nil;
                    [self popViewController];
                });
            });
        } else {
            // 录屏停止，隐藏黑色蒙版
            if (self.isShowingImage) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    self.blackMaskView.hidden = YES;
                });
            }
        }
    }
}


- (BOOL)isDeviceRecording {
    // 尝试创建 AVCaptureSession 来检测是否有其他应用在使用摄像头
    AVCaptureDevice *videoDevice = [AVCaptureDevice defaultDeviceWithMediaType:AVMediaTypeVideo];
    
    if (!videoDevice) {
        return NO; // 没有摄像头设备
    }
    
    // 检查摄像头是否被占用
    // 如果摄像头正在被其他应用使用，尝试获取访问权限会失败
    NSError *error = nil;
    AVCaptureDeviceInput *input = [AVCaptureDeviceInput deviceInputWithDevice:videoDevice error:&error];
    
    if (error) {
        // 检查错误类型，如果是摄像头被占用，返回 YES
        if (error.code == AVErrorDeviceAlreadyUsedByAnotherSession) {
            return YES; // 摄像头被其他 session 占用
        }
        // 其他错误（如权限问题）不视为录像
        return NO;
    }
    
    if (!input) {
        return NO; // 无法创建输入，但不一定是录像
    }
    
    // 尝试创建 session 并添加输入来验证摄像头是否可用
    AVCaptureSession *session = [[AVCaptureSession alloc] init];
    BOOL canAdd = [session canAddInput:input];
    
    if (canAdd) {
        // 可以添加输入，说明摄像头未被占用
        return NO;
    } else {
        // 无法添加输入，可能是摄像头被占用
        return YES;
    }
}


@end

