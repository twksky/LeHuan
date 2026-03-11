//
//  QX9_GCWishH5View_MY7.m
//  GCIM
//
//  Created by Auto on 2024/01/01.
//
//  全屏透明背景的 H5 view 封装类

#import "QX9_GCWishH5View_MY7.h"
#import <WebKit/WebKit.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCWishH5View_MY7 () <QX9_WebViewClientDelegate_MY7>

@property (nonatomic, strong) UIView *containerView;
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;
@property (nonatomic, weak) UIView *superView;
@property (nonatomic, strong) UIImageView *close;

@end

@implementation QX9_GCWishH5View_MY7

#pragma mark - Public Methods

+ (void)showWithUrl:(NSString *)url inView:(UIView *)superView {
    if (!url.length || !superView) {
        return;
    }
    
    QX9_GCWishH5View_MY7 *wishView = [[QX9_GCWishH5View_MY7 alloc] init];
    wishView.superView = superView;
    [wishView setupUI];
    [wishView loadUrl:url];
    [superView addSubview:wishView];
    
    // 添加动画效果
    wishView.alpha = 0;
    [UIView animateWithDuration:0.3 animations:^{
        wishView.alpha = 1;
    }];
}

- (void)dismiss {
    [UIView animateWithDuration:0.3 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

#pragma mark - Private Methods

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setupContainerView];
    }
    return self;
}

- (void)setupContainerView {
    // 设置全屏透明背景
    self.backgroundColor = [UIColor clearColor];
    self.frame = [UIScreen mainScreen].bounds;
    
    // 创建容器视图
    self.containerView = [[UIView alloc] initWithFrame:self.bounds];
    self.containerView.backgroundColor = [UIColor clearColor];
    [self addSubview:self.containerView];
    
    self.close = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"im_chat_wish_close"]];
    self.close.frame = CGRectMake(Screen_W-34, SafeArea_H+24, 24, 24);
    self.close.userInteractionEnabled = YES;
    // 添加点击手势，点击空白区域关闭
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTapGesture:)];
    tapGesture.cancelsTouchesInView = NO;
    [self.close addGestureRecognizer:tapGesture];
    
    [self addSubview:self.close];
}

- (void)setupUI {
    if (!self.superView) {
        return;
    }
    
    // 设置 frame 为全屏
    self.frame = self.superView.bounds;
    self.containerView.frame = self.bounds;
    
    // 创建 WebView Client
    self.webClient = [[QX9_GCWKWebViewClient_MY7 alloc] init];
    self.webClient.delegate = self;
    
    // 获取 WebView 并设置 frame
    WKWebView *webView = self.webClient.wkWebview;
    webView.frame = self.bounds;
    webView.backgroundColor = [UIColor clearColor];
    webView.opaque = NO;
    
    // 添加到容器视图
    [self.containerView addSubview:webView];
}

- (void)loadUrl:(NSString *)url {
    if (!url.length || !self.webClient) {
        return;
    }
    
    // 使用现有的 WebView Client 加载 URL
    // 注意：这里传入 nil 作为 currentVC，因为我们不需要导航功能
    [self.webClient reloadWebViewWithUrl:url currentVC:nil];
}

- (void)handleTapGesture:(UITapGestureRecognizer *)gesture {
    // 点击空白区域关闭（可选，如果需要点击关闭功能）
    // 这里暂时不实现，因为 H5 页面可能需要交互
    // 如果需要关闭功能，可以添加一个关闭按钮
    [self dismiss];
}

#pragma mark - QX9_WebViewClientDelegate_MY7

- (void)gc_webviewWithIsFullScreen:(BOOL)isFullScreen {
    // 处理全屏状态变化
}

- (void)gc_webviewWithTitle:(NSString *)title {
    // 处理标题变化
}

- (void)gc_webviewWithShowTvWall:(BOOL)showTvWall {
    // 处理电视墙显示
}

- (void)gc_webviewClose {
    // H5 页面请求关闭
    [self dismiss];
}

- (void)gc_webviewCloseBtn {
    self.close.hidden = YES;
}

- (void)gc_webviewDidStart {
    // 页面开始加载
}

- (void)gc_webviewDidFinish {
//     页面加载完成
//    self.close.hidden = YES;
}

- (void)gc_webViewDidFail {
    // 页面加载失败
    // 可以在这里显示错误提示或自动关闭
    // [self dismiss];
}

- (void)dealloc {
    GCLog(@"------- GCWishH5View dealloc -------");
}

@end

