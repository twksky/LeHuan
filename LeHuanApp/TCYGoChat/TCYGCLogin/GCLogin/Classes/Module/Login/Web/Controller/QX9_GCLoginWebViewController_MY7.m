//
//  GCLoginWebViewController.m
//  GCLogin
//
//  Created by pst on 2022/1/20.
//

#import "QX9_GCLoginWebViewController_MY7.h"
#import <WebKit/WebKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>

@interface QX9_GCLoginWebViewController_MY7 ()<WKNavigationDelegate,WKUIDelegate,WKScriptMessageHandler>
/** web */
@property (nonatomic, strong) WKWebView *GCWebView;
/// 进度条
@property (nonatomic, strong) UIProgressView *progressView;
@end

@implementation QX9_GCLoginWebViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubviews];
}

#pragma mark -- UI

-(void)configSubviews{
    [self loadUrl];
    [self.view addSubview:self.progressView];
    [self.view bringSubviewToFront:self.progressView];
}
#pragma mark -- lazy

- (WKWebView *)GCWebView {
    if (!_GCWebView) {
        _GCWebView = [[WKWebView alloc] initWithFrame:CGRectMake(0, NaviBar_H, Screen_W, Screen_H)];
        [_GCWebView addObserver:self forKeyPath:NSStringFromSelector(@selector(estimatedProgress)) options:0 context:nil];
        [_GCWebView addObserver:self forKeyPath:@"title" options:NSKeyValueObservingOptionNew context:NULL];
        _GCWebView.navigationDelegate = self;
        _GCWebView.UIDelegate = self;
        [self.view addSubview:_GCWebView];
    }
    return _GCWebView;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] initWithProgressViewStyle:UIProgressViewStyleDefault];
        _progressView.trackTintColor = [UIColor clearColor];
        // 高度默认有导航栏且有穿透效果
        _progressView.frame = CGRectMake(0, NaviBar_H, self.view.frame.size.width, 1);
        // 设置进度条颜色
        _progressView.tintColor = GCColor_Main;
    }
    return _progressView;
}
/// 页面加载完成之后调用
- (void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.progressView.alpha = 0.0;
        self.progressView.hidden = YES;
    });
    
}
/// 页面加载失败时调用
- (void)webView:(WKWebView *)webView didFailNavigation:(WKNavigation *)navigation withError:(NSError *)error {
     self.progressView.alpha = 0.0;
    self.progressView.hidden = YES;
}
#pragma mark -- action

// 加载web
-(void)loadUrl{
    NSString *url;
    switch (self.viewType) {
        case GCLoginWebViewControllerTypeUserProtocol:
        {
            url = [QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserPolicy];
        }
            break;
        case GCLoginWebViewControllerTypePrivacyPolicy:
        {
            url = [QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeSecretPolicy];
        }
            break;
        default:
            break;
    }
    NSURL *urlFinal = [NSURL URLWithString:url];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:urlFinal cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:10];
    [self.GCWebView loadRequest:request];
}

#pragma mark - wkWebview delegate

/// KVO
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if ([keyPath isEqualToString:NSStringFromSelector(@selector(estimatedProgress))] && object == self.GCWebView) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.progressView.alpha = 1.0;
            BOOL animated = self.GCWebView.estimatedProgress > self.progressView.progress;

            [self.progressView setProgress:self.GCWebView.estimatedProgress animated:animated];
            [self.progressView.superview bringSubviewToFront:self.progressView];
            if(self.GCWebView.estimatedProgress >= 0.97) {
                [UIView animateWithDuration:0.1 delay:0.3 options:UIViewAnimationOptionCurveEaseOut animations:^{
                    self.progressView.alpha = 0.0;
                } completion:^(BOOL finished) {
                    [self.progressView setProgress:0.0 animated:NO];
                }];
            }
        });

    }
    else if ([keyPath isEqualToString:@"title"]) {
        if (object == self.GCWebView) {
            self.title = self.GCWebView.title;
//            self.vcTitle = self.GCWebView.title;
        }
    }
}
- (void)dealloc {
    @try {
        [self.GCWebView removeObserver:self forKeyPath:@"title"];
        [self.GCWebView removeObserver:self forKeyPath:@"estimatedProgress"];
    } @catch (NSException *exception) {
        GCLog(@"exception is %@",exception);
    } @finally {
        
    }
}
@end
