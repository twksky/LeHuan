//
//  GCHomeDebugViewController.m
//  GCHome
//
//  Created by xqh on 2022/3/19.
//

#import "QX9_GCHomeDebugViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>
#import <GCPublic/QX9_GCViewControllerHelper_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>

@interface QX9_GCHomeDebugViewController_MY7 ()<QX9_WebViewClientDelegate_MY7>
/** webClient */
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;

///首页刷新时间
@property (nonatomic, strong) UITextField *refreshTimesTF;
/* tvView */
@property(nonatomic,strong)UIView *tvView;

@end

@implementation QX9_GCHomeDebugViewController_MY7

#pragma mark -- lazy
- (QX9_GCWKWebViewClient_MY7 *)webClient {
    if (!_webClient) {
        _webClient = [[QX9_GCWKWebViewClient_MY7 alloc] init];
        _webClient.delegate = self;
        [self.tvView addSubview:_webClient.wkWebview];
        [_webClient.wkWebview mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.tvView);
        }];
    }
    return _webClient;
}
#pragma mark -- UI

// 刷新电视墙weburl
-(void)reloadWebview{
    [self.webClient reloadWebViewWithUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeTVWall] currentVC:[QX9_GCViewControllerHelper_MY7 findCurrentShowingViewController]];
}
-(void)configSubviews{
    [self tvView];
    [self reloadWebview];
}
-(UIView *)tvView{
    if (!_tvView) {
        _tvView = [UIView new];
        _tvView.backgroundColor = [UIColor whiteColor];
        [self.view addSubview:_tvView];
        [_tvView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.centerY.offset(0);
            make.height.mas_equalTo(59);
        }];
    }
    return _tvView;
}
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.view.backgroundColor = UIColor.whiteColor;
    [self configSubviews];
    /*
    self.refreshTimesTF = [UITextField new];
    self.refreshTimesTF.placeholder = @"首页刷新时间";
    [self.refreshTimesTF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    self.refreshTimesTF.keyboardType = UIKeyboardTypeNumberPad;
    self.refreshTimesTF.leftViewMode = UITextFieldViewModeAlways;
    self.refreshTimesTF.text = [[NSUserDefaults standardUserDefaults] valueForKey:@"debug_homeRefreshTime"];
    
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 150, 22)];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 150, 22)];
    lab.text = @"首页刷新时间(ms)： ";
    lab.font = [UIFont systemFontOfSize:14];
    [v addSubview:lab];
    self.refreshTimesTF.leftView = v;
    [self.view addSubview:self.refreshTimesTF];
    
    [self.refreshTimesTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(NaviBar_H +10);
        make.right.offset(0);
        make.height.mas_equalTo(30);
    }];
    */
}


- (void)textFieldDidChange:(UITextField *)textField {
    if ([textField isEqual:self.refreshTimesTF]) {
        [[NSUserDefaults standardUserDefaults] setValue:textField.text forKey:@"debug_homeRefreshTime"];
    }

}


/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
