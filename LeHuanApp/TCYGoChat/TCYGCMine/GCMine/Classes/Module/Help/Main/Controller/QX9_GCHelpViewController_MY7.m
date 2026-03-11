//
//  GCHelpViewController.m
//  GCMine
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCHelpViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>

@interface QX9_GCHelpViewController_MY7 ()<QX9_WebViewClientDelegate_MY7,MWPageStateDelegate>
/** webClient */
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;

/* 导航栏标题 */
@property(nonatomic,strong)UILabel *titleLab;

@end

@implementation QX9_GCHelpViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self configSubviews];
}

-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    [self showNotNetworkView];
}

#pragma mark -- UI

-(void)configSubviews{
    GCLog(@"帮助反馈地址：%@",self.url);
    [self.webClient reloadWebViewWithUrl:self.url currentVC:self];
    [self setupNavBar];
}

#pragma mark -- lazy
- (QX9_GCWKWebViewClient_MY7 *)webClient {
    if (!_webClient) {
        _webClient = [[QX9_GCWKWebViewClient_MY7 alloc] init];
        _webClient.delegate = self;
        [self.view addSubview:_webClient.wkWebview];
        [_webClient.wkWebview mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H);
            make.left.right.bottom.equalTo(self.view);
        }];
    }
    return _webClient;
}
#pragma mark -- WebViewClientDelegate

// webview是否全屏
-(void)gc_webviewWithIsFullScreen:(BOOL)isFullScreen{
    if (isFullScreen) {
        [self.webClient.wkWebview mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
        self.navigationView.hidden = YES;
    }
    else{
        [self.webClient.wkWebview mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H);
            make.left.right.bottom.equalTo(self.view);
        }];
        self.navigationView.hidden = NO;
    }
}

// webview的标题(当非全屏时，可取title做导航栏标题)
-(void)gc_webviewWithTitle:(NSString *)title{
    if (title.length) {
        self.titleLab.text = title;
    }
}

/// 配置导航栏按钮
- (void)setupNavBar {
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    // 返回按钮
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(leftClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    // 标题
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.navigationView addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];
    titleLab.text = @"帮助与反馈";
    self.titleLab = titleLab;
}

#pragma mark -- action
// 返回
-(void)leftClicked:(UIButton *)button{
    
    if (self.webClient.wkWebview.canGoBack) {
        [self.webClient.wkWebview goBack];
    }
    else{
        [self.navigationController popViewControllerAnimated:YES];
    }
    
}
// 无网络
-(void)showNotNetworkView{
    if (!GCModuleService.isNetWorkReachable) {
        self.view.pageState = MWPageStateNetworkUnreachable;
    }
}

#pragma mark - MWPageStateDelegate 无网络

- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self.webClient reloadWebViewWithUrl:self.url currentVC:self];
            if (GCModuleService.isNetWorkReachable) {
                self.view.pageState = MWPageStateHidden;
            }
            break;
            
        default:
            break;
    }
}
@end
