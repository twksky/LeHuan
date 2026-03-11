//
//  GCRankingListViewController.m
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//

//  首页榜单webview（弃用，使用统一的wkweb控制器）
#import "QX9_GCRankingListViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>

@interface QX9_GCRankingListViewController_MY7 ()<QX9_WebViewClientDelegate_MY7,MWPageStateDelegate>

/** webClient */
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;
/* 标题 */
@property(nonatomic,strong)UILabel *titleLab;
/// 自定义导航返回
@property (nonatomic, strong) UIButton * navLeftBtn;



/// 榜单初始显示类型
@property (nonatomic, assign) GCRankingType type;
/// 类型对应的类型str
@property (nonatomic, copy) NSString * typeStr;
/// 二级默认索引
@property (nonatomic, assign) GCRankingSecTabType secIndex;
/* 当前加载的url */
@property(nonatomic,strong)NSString *currentUrl;
@end

@implementation QX9_GCRankingListViewController_MY7

/// 初始化 榜单
/// @param type 榜单类型
/// @param secIndex 二级tab索引 1 开始
- (instancetype)initWithType:(GCRankingType)type secIndex:(GCRankingSecTabType)secIndex {
    if (self = [super init]) {
        
        self.type = type;
        self.typeStr = [self getTypeStrWithType:type];
        self.secIndex = secIndex;
        
    }
    return self;
}

/// 通过类型获取 类型字符串
/// @param type 类型
- (NSString *)getTypeStrWithType:(GCRankingType)type {
   
    switch (type) {
        case GCRankingTypeLove:
        {
            return @"/love";
        }
            break;
        case GCRankingTypeGod:
        {
            return @"/god";
        }
            break;
        case GCRankingTypeWealth:
        {
            return @"/wealth";
        }
            break;
        case GCRankingTypeIdo:
        {
            return @"/ido";
        }
            break;
        case GCRankingTypeFamily:
        {
            return @"/family";
        }
            break;
        case GCRankingTypeCharm:
        {
            return @"/charm";
        }
            break;
        case GCRankingTypeVoice:
        {
            return @"/voice";
        }
            break;
            
        default:
            
            break;
    }
    
    return nil;
}

-(void)viewDidLoad{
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
    
    
    [self setupNavBar];
    
    //like this: /rank/love?type=value
    NSString *url = [NSString stringWithFormat:@"%@/rank",GCBaseH5Url];
    if (self.typeStr.length > 0 && self.secIndex > 0) {
        url =  [NSString stringWithFormat:@"%@/rank%@%@",GCBaseH5Url,self.typeStr,(self.secIndex > 0)?[NSString stringWithFormat:@"?type=%d",(int)self.secIndex]:nil];
    }
    self.currentUrl = url;
    [self.webClient reloadWebViewWithUrl:url currentVC:self];
}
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
    self.navLeftBtn = navLeftBtn;
        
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
            [self.webClient reloadWebViewWithUrl:self.currentUrl currentVC:self];
            if (GCModuleService.isNetWorkReachable) {
                self.view.pageState = MWPageStateHidden;
            }
            break;
            
        default:
            break;
    }
}
@end
