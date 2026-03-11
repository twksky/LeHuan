//
//  GCWKWebViewClient.m
//  AFBrowser
//
//  Created by pst on 2022/2/25.
//
//  H5交互文档地址：http://182.92.161.213/xuhui/gochat_doc/-/blob/main/JSAbrige%20.md
#import "QX9_GCWKWebViewClient_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCDefines_NativePage.h>
#import "QX9_GCPermission_MY7.h"
#import "GCGlobalJumpService.h"
#import <GCPublic/GCHomeTVFileModel.h>
#import <MWApi/MWDownloadGroup.h>
#import <GCPublic/QX9_GCFileTool_MY7.h>
#import <GCPublic/GCInviteIncomeModel.h>
#import "QX9_GCPlistInfo_MY7.h"

#pragma mark - 🌺🌺 GCWeakScriptMessageDelegate
@implementation GCWeakScriptMessageDelegate

- (instancetype)initWithDelegate:(id<WKScriptMessageHandler>)scriptDelegate {
    self = [super init];
    if (self) {
        _scriptDelegate = scriptDelegate;
    }
    return self;
}

- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    [self.scriptDelegate userContentController:userContentController didReceiveScriptMessage:message];
}

@end


#pragma mark - 🌺🌺 GCWKWebViewClient
@interface QX9_GCWKWebViewClient_MY7 ()<WKUIDelegate,WKScriptMessageHandler,WKNavigationDelegate>
/** http的token */
@property (nonatomic, strong) NSString *token;
/** url */
@property (nonatomic, strong) NSString *webUrl;
/* 当前控制器 */
@property(nonatomic,weak)UIViewController *currentVC;
/* js掉用原生方法数组 */
@property(nonatomic,strong)NSMutableArray *nativeMethodArrs;

@end

@implementation QX9_GCWKWebViewClient_MY7

#pragma mark - 生命周期
- (instancetype)init {
    self = [super init];
    if (self) {
        // 设置UA
        WeakSelf(self);
        [self.wkWebview evaluateJavaScript:@"navigator.userAgent"completionHandler:^(id result, NSError *error) {
            StrongSelf(self);
            NSString *userAgent = (NSString *)result;
            if (![userAgent containsString:@"QianXunWebview"]) {
                NSString *newUserAgent = [userAgent stringByAppendingString:@"QianXunWebview"];

                NSDictionary *dictionary = [NSDictionary dictionaryWithObjectsAndKeys:newUserAgent,@"UserAgent", nil];

                [[NSUserDefaults standardUserDefaults] registerDefaults:dictionary];
                [self.wkWebview setCustomUserAgent:newUserAgent];
            }
        }];
       
    }
    return self;
}

- (void)dealloc {
    GCLog(@"------- GCWKWebClient dealloc -------");
    @try {
        [self.wkWebview removeObserver:self forKeyPath:@"title"];
        [self removeScriptFunc];
    } @catch (NSException *exception) {
        GCLog(@"exception is %@",exception);
    } @finally {
        
    }
}


#pragma mark - Getter
- (WKWebView *)wkWebview {
    if (!_wkWebview) {
        //初始化WKWebViewConfiguration
        WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
        _wkWebview = [[WKWebView alloc] initWithFrame:CGRectZero configuration:config];
        if (@available(iOS 11.0, *)) {
            _wkWebview.scrollView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            // Fallback on earlier versions
        }
        _wkWebview.navigationDelegate = self;
//        _wkwebview.alpha = 0;
        _wkWebview.UIDelegate = self;
        _wkWebview.scrollView.bounces = NO;
        _wkWebview.backgroundColor = [UIColor clearColor];
        _wkWebview.opaque = NO;
        
        id proxy = [[GCWeakScriptMessageDelegate alloc] initWithDelegate:self];
        // 注册原生方法
        NSArray *methods = [self.nativeMethodArrs copy];
        [methods enumerateObjectsUsingBlock:^(NSString*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_wkWebview.configuration.userContentController addScriptMessageHandler:proxy name:obj];
        }];
        // 监听标题，记得移除
        [_wkWebview addObserver:self forKeyPath:@"title" options:NSKeyValueObservingOptionNew context:NULL];
    }
    return _wkWebview;
}

-(NSMutableArray *)nativeMethodArrs{
    if (!_nativeMethodArrs) {
        _nativeMethodArrs = [NSMutableArray new];
        //获取app信息
        [_nativeMethodArrs addObject:@"getAppInfo2QX"];
        //获取用户信息
        [_nativeMethodArrs addObject:@"getUserInfo2QX"];
        //是否全屏
        [_nativeMethodArrs addObject:@"setAppFullScreen2QX"];
        //关闭页面
        [_nativeMethodArrs addObject:@"closeWebView2QX"];
        //关闭按钮页面
        [_nativeMethodArrs addObject:@"closeBtnWebView2QX"];
        //跳转用户详情
        [_nativeMethodArrs addObject:@"goUserDetail2QX"];
        //跳转家族详情界面
        [_nativeMethodArrs addObject:@"goFamilyPage2QX"];
        //打开如何上电视
        [_nativeMethodArrs addObject:@"openWebView2QX"];
        //通用埋点事件
        [_nativeMethodArrs addObject:@"pageEventTracking2QX"];
        //h5跳原生界面
        [_nativeMethodArrs addObject:@"jumpClientPage2QX"];
        //是否显示电视墙
        [_nativeMethodArrs addObject:@"showTvWall2QX"];
        //分享页面
        [_nativeMethodArrs addObject:@"sharePage2QX"];
        //调用app充值弹窗
        [_nativeMethodArrs addObject:@"getAppRecharge2QX"];
        //获取当前家族群Id
        [_nativeMethodArrs addObject:@"getCurrentFamilyId2QX"];
        //获取电视墙json动画数据
        [_nativeMethodArrs addObject:@"getAnimationJSON2QX"];
        //保存图片到相册
        [_nativeMethodArrs addObject:@"saveImage2QX"];
        //分享动态
        [_nativeMethodArrs addObject:@"shareMoment2QX"];
        //联系客服
        [_nativeMethodArrs addObject:@"pushCustomerServiceAction"];
        //导出收益明细
        [_nativeMethodArrs addObject:@"exportIncomeData"];
        //导出邀请明细
        [_nativeMethodArrs addObject:@"exportInviteData"];
    }
    return _nativeMethodArrs;
}

/// 获取用户信息
- (NSDictionary *)getUserInfoDic{
    GCUserModel *userModel = MWCache.user;
    NSDictionary *dic = @{
        @"methodName":@"getUserInfo2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
            @"verifyToken":NoneNullString(self.token),
            @"userAccount":NoneNullString(userModel.account),
            @"userPhone":@(userModel.phone),
            @"userGender":@(userModel.gender),
            @"userId":@(userModel.userId),
            @"userName":NoneNullString(userModel.nickname),
            @"userAvatar":NoneNullString(userModel.avatar),
            @"package" : kPackageId,
            @"appId" : @(kAppId),
        },
    };
    return dic;
}

static NSArray * kThirdApp() {
    static NSArray *_thirdApp = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _thirdApp = [NSArray arrayWithObjects:@"weixin://wap/pay?",@"weixin",@"wechat",@"mqqapi",@"mqqwpa",@"alipays:",@"alipay",@"alipays",@"wxp://",@"wxp",@"tbopen",@"imeituan",@"imeituan://",@"openapp.jdmobile",@"openapp.jdmobile://",@"vipshop",@"tmall",@"zhihu",@"bilibili",@"weibo", nil];
    });
    return _thirdApp;
}


#pragma mark - 数据
/// 加载webview
-(void)reloadWebViewWithUrl:(NSString *)url currentVC:(UIViewController *)currentVC{
    self.webUrl = url;
    self.currentVC = currentVC;

    if (!url.length) return;
#if DEBUG
    BOOL isOn = [[NSUserDefaults.standardUserDefaults valueForKey:@"h5debug_switch"] boolValue];
    if ([self.webUrl containsString:@"http://123.57.139.215:9092"] || [self.webUrl containsString:@"http://192.168.199.91:8082"]) {
        // 清汤本机
        if (isOn) {
            self.webUrl = [self.webUrl stringByReplacingOccurrencesOfString:@"http://123.57.139.215:9092" withString:@"http://192.168.199.91:8082"];
        }
    }
#endif
    NSURL *urlFinal = [NSURL URLWithString:self.webUrl];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:urlFinal cachePolicy:NSURLRequestUseProtocolCachePolicy timeoutInterval:10];
    [self.wkWebview loadRequest:request];
}

/// 获取http的token
-(void)requestHttpToken{
    WeakSelf(self);
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSDictionary *dic = response.data;
            if (dic[@"token"]) {
                weakself.token = dic[@"token"];
                NSDictionary *params = [weakself getUserInfoDic];
                // 调用js方法传参
                [weakself nativeCallJsWithParams:params completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
                    
                }];
            }else{
                [weakself nativeCallJsWithParams:@{} completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
                    
                }];
            }
        }else{
            [weakself nativeCallJsWithParams:@{} completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
                
            }];
        }
    }]getHttpToken];
}


#pragma mark - WKNavigationDelegate
/// 页面开始加载
- (void)webView:(WKWebView *)webView didStartProvisionalNavigation:(null_unspecified WKNavigation *)navigation{
    GCLog(@"网页开始加载");
    if ([self.delegate respondsToSelector:@selector(gc_webviewDidStart)]) {
        [self.delegate gc_webviewDidStart];
    }
}

/// 页面加载完成
-(void)webView:(WKWebView *)webView didFinishNavigation:(WKNavigation *)navigation{
    GCLog(@"网页加载完成");
    if ([self.delegate respondsToSelector:@selector(gc_webviewDidFinish)]) {
        [self.delegate gc_webviewDidFinish];
    }
}

/// 网页加载失败调用该方法
- (void)webView:(WKWebView *)webView didFailProvisionalNavigation:(null_unspecified WKNavigation *)navigation withError:(NSError *)error{
    GCLog(@"【webView didFailProvisionalNavigation】%@:%@", self.webUrl, error);
    if ([self.delegate respondsToSelector:@selector(gc_webViewDidFail)]) {
        [self.delegate gc_webViewDidFail];
    }
}

/// 在发送请求之前，决定是否跳转，重定向
- (void)webView:(WKWebView *)webView decidePolicyForNavigationAction:(WKNavigationAction *)navigationAction decisionHandler:(void (^)(WKNavigationActionPolicy))decisionHandler {
    // ------  对scheme:相关的scheme处理 -------
    // 若遇到微信、支付宝、QQ支付等相关scheme，则跳转到本地App
    NSString *scheme = navigationAction.request.URL.scheme;
    
    // 判断scheme是否是 http或者https，并返回BOOL的值
    GCLog(@"------------------------------------------------ scheme = %@    request.URL = %@ -------- host = %@",scheme,navigationAction.request.URL,navigationAction.request.URL.host);
    if ([kThirdApp() containsObject:scheme]) {
        // 跳转相关客户端
        [[UIApplication sharedApplication] openURL:navigationAction.request.URL options:@{} completionHandler:^(BOOL success) {
            if (success) {
                
            } else {
                // 如果跳转失败，则弹窗提示客户
                // 设置弹窗
//                [MWAlerter alertTitle:@"提示" msg:@"未检测到该客户端。" leftTitle:nil leftAction:nil rightTitle:@"确定" rightAction:nil hideWhenTouchOutside:YES];
            }
        }];
    } else if ([navigationAction.request.URL.host isEqualToString:@"apps.apple.com"] ||
               [navigationAction.request.URL.scheme isEqualToString:@"itms-apps"] ||
               [navigationAction.request.URL.absoluteString containsString:@"ituns.apple.com"]) {
        [[UIApplication sharedApplication] openURL:navigationAction.request.URL options:@{} completionHandler:^(BOOL success) {
            
        }];
    }
    // 确认可以跳转，必须实现该方法，不实现会报错
    decisionHandler(WKNavigationActionPolicyAllow);
}

- (void)webViewWebContentProcessDidTerminate:(WKWebView *)webView {
    //避免返回白屏
    [self.wkWebview reload];
}


#pragma mark - WKScriptMessageHandler(js 执行原生方法回调)
- (void)userContentController:(WKUserContentController *)userContentController didReceiveScriptMessage:(WKScriptMessage *)message {
    if (message.name.length == 0) {
        return;
    }
    SEL selector = NSSelectorFromString([NSString stringWithFormat:@"%@:", message.name]);
    if ([self respondsToSelector:selector]) {
        [self performSelector:selector withObject:message.body];
    }
}


#pragma mark - UIDelegate js获取原生字符串
- (void)webView:(WKWebView *)webView runJavaScriptTextInputPanelWithPrompt:(NSString *)prompt defaultText:(nullable NSString *)defaultText initiatedByFrame:(WKFrameInfo *)frame completionHandler:(void (^)(NSString * _Nullable result))completionHandler{
    NSError *err = nil;
    NSData *data = [prompt dataUsingEncoding:NSUTF8StringEncoding];
    NSDictionary *dataDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&err];
    GCLog(@"%@",dataDic);
}


#pragma mark - 交互
/// 移除交互方法
-(void)removeScriptFunc{
    for (NSString *methodString in self.nativeMethodArrs) {
        [self.wkWebview.configuration.userContentController removeScriptMessageHandlerForName:methodString];
    }
}

/// 原生调用js方法
- (void)nativeCallJsWithParams:(NSDictionary *)params completionHandler:(void(^)(id _Nullable result, NSError * _Nullable error))completionHanlder {
    if (!params) {
        return;
    }
    NSString *paramsJosn = [params yy_modelToJSONString];
    NSString *jsFuncStr = [NSString stringWithFormat:@"appCallBackResult2QX('%@')",paramsJosn];
    [self.wkWebview evaluateJavaScript:jsFuncStr completionHandler:^(id _Nullable result, NSError * _Nullable error) {
        GCLog(@"%@",error);
    }];
}


#pragma mark - js执行原生方法
/// 跳转客服页面
- (void)pushCustomerServiceAction:(id)jsonData {
    [GCMineModuleService pushCustomerServiceViewController];
}

// 获取app信息
-(void)getAppInfo2QX:(id)jsonData{
    CGFloat navH = NaviBar_H/2.0;
    NSString *appInnerVersion = [NSString gc_innerVersion];
    BOOL cameraAuth = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Camera];
    BOOL photoLibAuth = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Photos];
    NSDictionary *dic = @{
        @"methodName":@"getAppInfo2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
            @"appNavBarHeight":@(navH),
            @"appVersion":appInnerVersion.length ? appInnerVersion : @"",
            @"appDeviceInfo":@{
                @"authoritys":@{
                    @"camera": @(cameraAuth),   //相机
                    @"photoLib": @(photoLibAuth), //相册
                }, //权限表
            },//app 设备信息， 预留字段，可暂不返回
            @"appEnv": GoChat.isAppReviewing ? @"audit" : @"",
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
}
// 获取用户信息
-(void)getUserInfo2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    if (messageBodyDic[@"requireToken"]) {
        NSString *reuireToken = [NSString stringWithFormat:@"%@",messageBodyDic[@"requireToken"]];
        BOOL isRequire = [reuireToken boolValue];
        if (isRequire) {
            [self requestHttpToken];
        }
        else{
            NSDictionary *dic = [self getUserInfoDic];
            // 调用js方法传参
            [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
                
            }];
        }
    }
}

// 是否要全屏
-(void)setAppFullScreen2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    if (messageBodyDic[@"fullScreen"]) {
        NSString *fullScreen = [NSString stringWithFormat:@"%@",messageBodyDic[@"fullScreen"]];
        BOOL isFull = [fullScreen boolValue];
        if ([self.delegate respondsToSelector:@selector(gc_webviewWithIsFullScreen:)]) {
            [self.delegate gc_webviewWithIsFullScreen:isFull];
        }
    }
    NSDictionary *dic = @{
        @"methodName":@"setAppFullScreen2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
}
// 关闭页面
-(void)closeWebView2QX:(id)jsonData{
    NSDictionary *dic = @{
        @"methodName":@"closeWebView2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    if (self.currentVC.navigationController.viewControllers.count > 1) {
        [self gc_closeWebView];
    }
    else{
        if ([self.delegate respondsToSelector:@selector(gc_webviewClose)]) {
            [self.delegate gc_webviewClose];
        }
    }
}

-(void)closeBtnWebView2QX:(id)jsonData{
    NSDictionary *dic = @{
        @"methodName":@"closeBtnWebView2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    if ([self.delegate respondsToSelector:@selector(gc_webviewCloseBtn)]) {
        [self.delegate gc_webviewCloseBtn];
    }
}

// 用户详情页面
-(void)goUserDetail2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    NSDictionary *dic = @{
        @"methodName":@"goUserDetail2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    if (messageBodyDic[@"userId"]) {
        NSString *userId = [NSString stringWithFormat:@"%@",messageBodyDic[@"userId"]];
        // 跳转用户详情
        [self gc_goUserDetailWithUserId:[userId longLongValue]];
    }
}
// 跳转家族详情界面
-(void)goFamilyPage2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    NSDictionary *dic = @{
        @"methodName":@"goFamilyPage2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    if (messageBodyDic[@"familyId"]) {
        NSString *familyId = [NSString stringWithFormat:@"%@",messageBodyDic[@"familyId"]];
        // 跳转家族详情
        [self gc_goFamilyDetailWithFamilyId:[familyId longLongValue]];
    }
}
// 打开新的webview
-(void)openWebView2QX:(id)jsonData{
    NSDictionary *dic = @{
        @"methodName":@"openWebView2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    if (messageBodyDic[@"url"]) {
        NSString *url = [NSString stringWithFormat:@"%@",messageBodyDic[@"url"]];
        GCLog(@"%@",url);
        [self gc_openWebViewWithUrl:url];
    }
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
}
// 通用埋点事件
-(void)pageEventTracking2QX:(id)jsonData{
    NSDictionary *dic = @{
        @"methodName":@"pageEventTracking2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    if (messageBodyDic[@"actionId"] && messageBodyDic[@"params"]) {
        NSString *actionId = messageBodyDic[@"actionId"];
        NSDictionary *params = messageBodyDic[@"params"];
        NSString *cellName = @"";
        if (params[@"btnName"]) {
            cellName = params[@"btnName"];
        }
        if (actionId.length && cellName.length) {
        }
    }
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
}
// h5跳原生界面
-(void)jumpClientPage2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    NSDictionary *dic = @{
        @"methodName":@"jumpClientPage2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    if (messageBodyDic[@"pageKey"]) {
        NSString *jumpStr = [NSString stringWithFormat:@"%@",messageBodyDic[@"pageKey"]];
        GCGlobalJumpModel *model = [GCGlobalJumpModel.new initWithJumpType:GCGlobalJumpTypeNative jumpUrl:jumpStr exParam:nil];
        [GCGlobalJumpService jumpWithModel:model];
    }
}
// 是否显示电视墙
-(void)showTvWall2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    NSDictionary *dic = @{
        @"methodName":@"showTvWall2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    if (messageBodyDic[@"show"]) {
       // BOOL isShow = [messageBodyDic[@"show"] boolValue];
        BOOL isShow = YES;
        if ([self.delegate respondsToSelector:@selector(gc_webviewWithShowTvWall:)]) {
            [self.delegate gc_webviewWithShowTvWall:isShow];
        }
    }
}

// 分享页面
-(void)sharePage2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    NSDictionary *dic = @{
        @"methodName":@"sharePage2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    
    QX9_GCShareItem_MY7 * shareItem = [QX9_GCShareItem_MY7 new];
//    shareItem.title = [NSString stringWithFormat:@"%@",messageBodyDic[@"shareTitle"]?:@"邀请好友领现金"];
//    shareItem.title = [NSString stringWithFormat:@"Hi 我是%@",MWCache.user.nickname];
//    shareItem.des = [NSString stringWithFormat:@"快来%@APP，我们认识一下吧~",kAppName];
    shareItem.title = [NSString stringWithFormat:@"邀请码："];
    shareItem.des = [NSString stringWithFormat:@"%@",MWCache.user.inviteCode];
    shareItem.contentId = 0;
    shareItem.iconUrl = [NSString stringWithFormat:@"%@",messageBodyDic[@"shareIcon"]?:@""];
    shareItem.shareType = GCShareContentTypeApp;
    shareItem.contentUrl = [NSString stringWithFormat:@"%@",messageBodyDic[@"shareUrl"]?:@""];
    
    [MWAlerter alertShareWithItem:shareItem];
    
}

// 调用app充值弹窗
-(void)getAppRecharge2QX:(id)jsonData{
    NSDictionary *dic = @{
        @"methodName":@"getAppRecharge2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
    // 充值弹窗，FrontPage埋点需传 ...
    NSString *frontPage = self.familyId > 0 ? @"抽奖活动" : @"";
    [MWAlerter alertBalanceNotEnoughWithFrontPage:frontPage isFake:NO];
}
// 获取当前家族群Id
-(void)getCurrentFamilyId2QX:(id)jsonData{
    NSDictionary *dic = @{
        @"methodName":@"getCurrentFamilyId2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
            @"familyId":@(self.familyId),
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        
    }];
}
// 获取电视墙json文件
-(void)getAnimationJSON2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    // json动画id 0代表查询全部动画，否则：对应id的动画
    NSMutableArray *animationArr = [NSMutableArray arrayWithArray:@[]];
    if (messageBodyDic[@"id"]) {
        NSInteger fileId = [NSString stringWithFormat:@"%@",messageBodyDic[@"id"]].integerValue;
        // 文件路径
        NSFileManager *fileManager = [NSFileManager defaultManager];
        NSString *cachePath = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES).firstObject;
        cachePath = [NSString stringWithFormat:@"%@/MWDownloaderCache/",cachePath];
        // 全部
        if (fileId == 0) {
            for (GCHomeTVFileModel *model in MWCache.tVFileItemsModel) {
                NSString *locPath = [MWDownloadGroup filePathForUrl:model.fileUrl];
                NSData *data = [fileManager contentsAtPath:locPath];
                NSDictionary *dataDic;
                if (data) {
                    dataDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
                }
                if (!dataDic) {
                    dataDic = @{};
                }
                NSDictionary *dic = @{
                    @"id":@(model.fileId.intValue),
                    @"data":dataDic,
                };
                [animationArr addObject:dic];
            }
        }
        // 指定id
        else{
            for (GCHomeTVFileModel *model in MWCache.tVFileItemsModel) {
                if (model.fileId.integerValue == fileId) {
                    NSString *locPath = [MWDownloadGroup filePathForUrl:model.fileUrl];
                    NSData *data = [fileManager contentsAtPath:locPath];
                    NSDictionary *dataDic;
                    if (data) {
                        dataDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:nil];
                    }
                    if (!dataDic) {
                        dataDic = @{};
                    }
                    NSDictionary *dic = @{
                        @"id":@(model.fileId.intValue),
                        @"data":dataDic,
                    };
                    [animationArr addObject:dic];
                }
            }
        }
        
    }
    NSDictionary *dic = @{
        @"methodName":@"getAnimationJSON2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
            @"animation":animationArr.count ? animationArr : @[],
        },
    };
    // 如果没有获取到数据，尝试去下载一次
    if (!animationArr.count) {
        [GCApi.new downloadTVWallResourceCompletionHandler:nil];
    }
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        GCLog(@"获取json动画：%@",error);
    }];
}
// 保存图片到相册
-(void)saveImage2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    if (messageBodyDic[@"image"]) {
        NSString *imgBase64 = @"";
        
        imgBase64 = [NSString stringWithFormat:@"%@",messageBodyDic[@"image"]];
        NSArray *tempArr = [imgBase64 componentsSeparatedByString:@","];
        if (tempArr.count) {
            imgBase64 = tempArr[tempArr.count - 1];
        }
        NSData *imgData = [[NSData alloc]initWithBase64EncodedString:imgBase64 options:NSDataBase64DecodingIgnoreUnknownCharacters];
        UIImage *img = [UIImage new];
        if (imgData) {
            img = [UIImage imageWithData:imgData];
            img = img != nil ? img : [UIImage new];
            // 保存相册
            [QX9_GCFileTool_MY7 saveImageToAlbum:img completion:^(NSError *error) {
                GCLog(@"%@",error);
                if (error == nil) {
                    MWToast.showMsg(@"已保存");
                }
                else{
                    MWToast.showMsg(@"保存失败");
                }
            }];
            // 保存相册
//            if ([self.currentVC respondsToSelector:@selector(image:didFinishSavingWithError:contextInfo:)]) {
//                UIImageWriteToSavedPhotosAlbum(img, self.currentVC, @selector(image:didFinishSavingWithError:contextInfo:), NULL);
//            }
        }
    }
    NSDictionary *dic = @{
        @"methodName":@"saveImage2QX",
        @"code":@(1),
        @"msg":@"",
        @"data":@{
        },
    };
    // 调用js方法传参
    [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
        GCLog(@"%@",error);
    }];
}
// 分享动态
-(void)shareMoment2QX:(id)jsonData{
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    WeakSelf(self);
    [GCMomentModuleService publishMomentWithParms:messageBodyDic completion:^(BOOL isSuccess, NSString *errStr) {
        if (isSuccess) {
            MWToast.showMsg(@"已发布动态");
        }
        else{
            MWToast.showMsg(errStr.length ? errStr : @"发布失败");
        }
       
        StrongSelf(self);
        NSDictionary *dic = @{
            @"methodName":@"shareMoment2QX",
            @"code":@(isSuccess),
            @"msg":@"",
            @"data":@{
            },
        };
        // 调用js方法传参
        [self nativeCallJsWithParams:dic completionHandler:^(id  _Nullable result, NSError * _Nullable error) {
            GCLog(@"%@",error);
        }];
    }];
}

/// 导出收益明细
- (void)exportIncomeData:(id)jsonData {
    
    NSDictionary *messageBodyDic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    
    if(messageBodyDic.allKeys.count == 0){
        return;
    }
    
    int32_t dayNum = [messageBodyDic[@"dayNum"] intValue];
    
    
    [[[[[GCApi.new makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCInviteIncomeModel.class] makeDataKeyPath:@"data.contributionItem"] makeSuccessHandler:^(MWResponseModel *response) {
        [QX9_GCFileTool_MY7 exportIncomeData:response.data num:dayNum];
    }] getInviceIncomeSelf:dayNum];
}

/// 导出邀请明细
- (void)exportInviteData:(id)jsonData {
    int32_t dayNum = 7;
    NSDictionary *dic = [NSDictionary dictionaryWithJson:jsonData deleteSpecialChar:YES];
    [[[[[GCApi.new makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCInviteIncomeModel.class] makeDataKeyPath:@"data.contributionItem"] makeSuccessHandler:^(MWResponseModel *response) {
        [QX9_GCFileTool_MY7 exportInviteData:response.data nickname:dic[@"nickname"]];
    }] getInviceIncome:[dic[@"userId"] longLongValue] num:dayNum];
}


- (void)callAuthPage2QX:(id)jsonData
{
    
}



#pragma mark - 原生方法
// 关闭webview
-(void)gc_closeWebView{
    [self.currentVC.navigationController popViewControllerAnimated:YES];
}

-(void)gc_webviewCloseBtn{
    
}

// 跳转用户详情
-(void)gc_goUserDetailWithUserId:(int64_t)userId{
    UIViewController *vc = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeNone];
    [self.currentVC.navigationController pushViewController:vc animated:YES];
}

// 跳转家族详情界面
-(void)gc_goFamilyDetailWithFamilyId:(int64_t)familyId{
    UIViewController *vc = [GCIMModuleService getChatRoomDetaillViewControllerWithRoomId:familyId];
    [self.currentVC.navigationController pushViewController:vc animated:YES];
}

// 打开新的webview（例：如何上电视）
-(void)gc_openWebViewWithUrl:(NSString *)url{
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:url];
    [self.currentVC.navigationController pushViewController:vc animated:YES];
}



#pragma mark - KVO
- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey,id> *)change context:(void *)context {
    if ([keyPath isEqualToString:@"title"]) {
        if ([self.delegate respondsToSelector:@selector(gc_webviewWithTitle:)]) {
            [self.delegate gc_webviewWithTitle:self.wkWebview.title];
        }
    }
}


@end

