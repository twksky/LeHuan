//
//  GCWKWebviewViewController.m
//  GCPublic
//
//  Created by pst on 2022/2/26.
//

#import "QX9_GCWKWebviewViewController_MY7.h"
#import <WebKit/WebKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>

@interface QX9_GCWKWebviewViewController_MY7 ()<QX9_WebViewClientDelegate_MY7,MWPageStateDelegate>
/** webClient */
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;
/* 标题 */
@property(nonatomic,strong)UILabel *titleLab;
/// 自定义导航返回
@property (nonatomic, strong) UIButton * navLeftBtn;
/* loading */
@property(nonatomic,strong)MOAnimationView *loadingView;
@end

@implementation QX9_GCWKWebviewViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubviews];
}

-(void)dealloc{
    GCLog(@"释放");
}
#pragma mark -- UI

-(void)configSubviews{
    self.statusBarStyle = MWStatusBarStyleDarkContent;
    [self setupNavBar];
    if (self.url) {
        [self.webClient reloadWebViewWithUrl:self.url currentVC:self];
    } else {
        [self observerUrl];
    }
}

-(MOAnimationView *)loadingView{
    if (!_loadingView) {
        _loadingView = [[MOAnimationView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
        _loadingView.userInteractionEnabled = NO;
        [_loadingView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_loadingView makeContentModel:UIViewContentModeScaleAspectFill];
        [_loadingView makeAnimationWithName:@"loading" subdirectory:@"Assets" bundle:GCModuleService.assetsBundle];
        [self.view addSubview:_loadingView];
        _loadingView.center = self.view.center;
    }
    return _loadingView;
}

#pragma mark - obser Url

- (void)observerUrl {
    WeakSelf(self);
    [self.KVOController unobserve:self];
    [self.KVOController observe:self keyPath:GCKeyPath(self, url) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakself.webClient reloadWebViewWithUrl:weakself.url currentVC:weakself];
    }];
}

#pragma mark -

- (QX9_GCWKWebViewClient_MY7 *)webClient {
    if (!_webClient) {
        _webClient = [[QX9_GCWKWebViewClient_MY7 alloc] init];
        _webClient.delegate = self;
        [self.view addSubview:_webClient.wkWebview];
        [_webClient.wkWebview mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H);
            make.left.right.bottom.equalTo(self.view);
        }];
    }
    return _webClient;
}


- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.hidesNavigationBar = YES;
}
-(void)viewDidAppear:(BOOL)animated{
    [super viewDidAppear:animated];
    [self showNotNetworkView];
}
/// 配置导航栏按钮
- (void)setupNavBar {
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    // 返回按钮
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(leftClicked:) forControlEvents:UIControlEventTouchUpInside];
    self.navLeftBtn = navLeftBtn;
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
    titleLab.text = @"";
    self.titleLab = titleLab;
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
    self.titleLab.text = title;
}

// WKNavigationDelegate - 页面开始加载
- (void)gc_webviewDidStart{
    self.loadingView.hidden = NO;
    [self.loadingView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
}

// WKNavigationDelegate - 页面加载完成
-(void)gc_webviewDidFinish{
    self.loadingView.hidden = YES;
    [self.loadingView stop];
}

// WKNavigationDelegate - 网页加载失败调用该方法
- (void)gc_webViewDidFail{
    self.loadingView.hidden = YES;
    [self.loadingView stop];
}

#pragma mark - action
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

#pragma mark - 保存相册
// 保存到相册
//- (void)image:(UIImage *)image didFinishSavingWithError:(NSError *)error contextInfo:(void*) contextInfo{
//    if(error){
//        GCLog(@"保存到相册失败");
//        MWToast.showMsg(@"保存失败");
//    }else{
//        MWToast.showMsg(@"保存成功");
//        GCLog(@"保存到相册成功");
//    }
//}
@end
