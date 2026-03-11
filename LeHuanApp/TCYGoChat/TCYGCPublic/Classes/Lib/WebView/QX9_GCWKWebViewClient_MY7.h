//
//  GCWKWebViewClient.h
//  AFBrowser
//
//  Created by pst on 2022/2/25.
//
//  webView配置类
#import <Foundation/Foundation.h>
#import <WebKit/WebKit.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

@protocol QX9_WebViewClientDelegate_MY7 <NSObject>

// webview是否全屏
-(void)gc_webviewWithIsFullScreen:(BOOL)isFullScreen;

// webview的标题(当非全屏时，可取title做导航栏标题)
-(void)gc_webviewWithTitle:(NSString *)title;

// /是否显示电视墙
-(void)gc_webviewWithShowTvWall:(BOOL)showTvWall;

// 关闭页面
-(void)gc_webviewClose;
// 关闭关闭按钮
-(void)gc_webviewCloseBtn;

// WKNavigationDelegate - 页面开始加载
- (void)gc_webviewDidStart;

// WKNavigationDelegate - 页面加载完成
-(void)gc_webviewDidFinish;

// WKNavigationDelegate - 网页加载失败调用该方法
- (void)gc_webViewDidFail;

@end

@interface QX9_GCWKWebViewClient_MY7 : NSObject
/** delegate */
@property (nonatomic, weak) id <QX9_WebViewClientDelegate_MY7> delegate;
/** webview */
@property (nonatomic, strong) WKWebView *wkWebview;

/* 当前家族群id（V1.0.1:活动需要） */
@property (nonatomic,assign) int64_t familyId;

/*
 * 加载webview
 * url:网页地址
 * currentVC:当前控制器，用于内部跳转页面
 */
-(void)reloadWebViewWithUrl:(NSString *)url currentVC:(UIViewController *)currentVC;
@end



@interface GCWeakScriptMessageDelegate : NSObject<WKScriptMessageHandler>

@property (nonatomic, weak) id<WKScriptMessageHandler> scriptDelegate;

- (instancetype)initWithDelegate:(id<WKScriptMessageHandler>)scriptDelegate;

@end

NS_ASSUME_NONNULL_END
