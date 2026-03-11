//
//  QX9_GCChatVideoBrowser_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/6/9.
//

#import "QX9_GCChatVideoBrowser_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFBrowser/AFBrowserViewController.h>
#import <YYCategories/YYCategoriesMacro.h>


@interface QX9_GCChatVideoBrowser_MY7 ()<AFBrowserDelegate>


//浏览器
@property (nonatomic, weak) AFBrowserViewController *browser;

@property (nonatomic, copy) NSString *videoLink;

@property (nonatomic, copy) NSString *videoPic;

//返回按钮
@property (nonatomic, strong) UIButton *backBtn;

@property (nonatomic, strong) UIButton *callVideoBtn;


@end

@implementation QX9_GCChatVideoBrowser_MY7



- (void)browserVideoLink:(NSString *)videoLink pic:(NSString *)videoPic currentIndex:(NSUInteger)currentIndex
{
    //_videoItem = videoItem;
    _videoLink = videoLink;
    _videoPic = videoPic;

    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(currentIndex).makeDelegate(self);
    AFBrowserViewController *browser = AFBrowserViewController.new.makeConfiguration(configuration);
    [browser browse];
    self.browser = browser;
    
}

#pragma mark - getters

- (UIButton *)backBtn {
    if (!_backBtn) {
        _backBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"] forState:UIControlStateNormal];
        [_backBtn setImageEdgeInsets:UIEdgeInsetsMake(4, 4, 4, 4)];
        [_backBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _backBtn;
}

- (UIButton *)callVideoBtn
{
    if(!_callVideoBtn){
        _callVideoBtn = UIButton.new;
        [_callVideoBtn addTarget:self action:@selector(callVideoActions) forControlEvents:UIControlEventTouchUpInside];
        _callVideoBtn.backgroundColor = GCColor_Main;
        _callVideoBtn.titleLabel.font = GCFont_Regular(14);
        [_callVideoBtn setTitle:@"与她视频" forState:UIControlStateNormal];
        _callVideoBtn.layer.cornerRadius = 6.0f;
        
    }
    return _callVideoBtn;
}

- (void)configSubView
{
    [self.browser.view addSubview:self.backBtn];
    [self.browser.view addSubview:self.callVideoBtn];
    
    [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.size.mas_equalTo(CGSizeMake(30, 30));
        make.centerY.equalTo(self.browser.view.mas_top).offset(StatusBar_H + 22);
    }];
    
    [self.callVideoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.browser.view.mas_centerX);
        make.bottom.equalTo(self.browser.view.mas_bottom).offset(-SafeArea_H -10);
        make.height.equalTo(@(44));
        make.width.equalTo(@(120));
    }];
}

#pragma mark - actions

- (void)backAction
{
    [self.browser dismissViewControllerAnimated:YES completion:nil];
}

- (void)callVideoActions
{
    [self backAction];
    if(self.videoCallHandler){
        self.videoCallHandler();
    }
}

#pragma mark - AFBrowserDelegate

/**
 * @brief 返回item的数量
 */
- (NSInteger)numberOfItemsInBrowser:(AFBrowserViewController *)browser {
    return 1;
}

/**
 * @brief 构造item数据源，AFBrowser会自动缓存item
 */
- (AFBrowserItem *)browser:(AFBrowserViewController *)browser itemForBrowserAtIndex:(NSInteger)index {
    AFBrowserVideoItem *item = [AFBrowserItem itemWithVideo:self.videoLink coverImage:self.videoPic duration:0 width:0 height:0];
    item.videoControlEnable = NO;
    item.loop = YES;
    return item;
}

/// 浏览器加载完成，可以在这里自定义浏览器的UI
- (void)viewDidLoadBrowser:(AFBrowserViewController *)browser {
//    self.supplementView.frame = browser.view.bounds;
//    [self.supplementView updateWithPraiseNum:self.momentCellItem.praiseNum isPraised:self.momentCellItem.isPraised pageNum:self.dataSource.count > 1 ? self.dataSource.count : 0 liked:self.momentCellItem.isLiked showLikeBtn:MWCache.user.userId != self.momentCellItem.userId];
//    [browser.view addSubview:self.supplementView];
    [self configSubView];
}

/// 监听滚动回调
- (void)browser:(AFBrowserViewController *)browser didScroll:(UIScrollView *)scrollView atIndex:(NSInteger)index {
   
}

- (BOOL)browser:(AFBrowserViewController *)browser tapActionAtIndex:(NSInteger)index {
    //self.supplementView.showSubViews = !self.supplementView.showSubViews;
    return NO;
}

- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index {

    return self.transView;
}

/// 视频下载失败
- (void)browser:(AFBrowserViewController *)browser loadVideoFailed:(AFBrowserItem *)item error:(NSError *)error {
    
    if (error.code == MWDownloadBlockCode) {
        // 违规视频，更新状态
//        if ([item.content isKindOfClass:NSString.class]) {
//            NSMutableArray *array = [NSMutableArray arrayWithArray:MWCache.blockVideoUrls];
//            [array addObject:item.content];
//            MWCache.blockVideoUrls = array;
//        }
    }
}

- (UINavigationController *)navigationControllerForBrowser:(AFBrowserViewController *)browser {
    return [[GCNavigationController alloc] initWithRootViewController:browser];
}

- (void)didDismissBrowser:(AFBrowserViewController *)browser
{
    if(self.didDismiss) self.didDismiss();
    
}

@end
