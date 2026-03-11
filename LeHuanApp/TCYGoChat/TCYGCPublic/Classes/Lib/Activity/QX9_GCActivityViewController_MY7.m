//
//  GCActivityViewController.m
//  AFBrowser
//
//  Created by pst on 2022/3/31.
//

#import "QX9_GCActivityViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>
@interface QX9_GCActivityViewController_MY7 ()<QX9_WebViewClientDelegate_MY7>
/** webClient */
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;
@end

@implementation QX9_GCActivityViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    [self configSubview];
}
- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    MWCache.isInChatVc = YES;
}
#pragma mark - UI

-(void)configSubview{
//    self.view.backgroundColor = [UIColor clearColor];
    UIColor *color = [UIColor blackColor];
    self.view.backgroundColor = [color colorWithAlphaComponent:0];
    self.webClient.familyId = self.familyId;
    [self.webClient reloadWebViewWithUrl:self.webUrl currentVC:self];
}
#pragma mark -- lazy
- (QX9_GCWKWebViewClient_MY7 *)webClient {
    if (!_webClient) {
        _webClient = [[QX9_GCWKWebViewClient_MY7 alloc] init];
        _webClient.delegate = self;
        [self.view addSubview:_webClient.wkWebview];
        [_webClient.wkWebview mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
    }
    return _webClient;
}

#pragma mark - WebViewClientDelegate
// 关闭页面
-(void)gc_webviewClose{
    [self dismissViewControllerAnimated:YES completion:nil];
}
@end
