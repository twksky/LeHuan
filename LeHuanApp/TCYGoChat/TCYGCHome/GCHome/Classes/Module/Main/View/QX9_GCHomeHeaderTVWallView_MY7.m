//
//  GCHomeHeaderTVWallView.m
//  GCHome
//
//  Created by pst on 2022/2/17.
//

#import "QX9_GCHomeHeaderTVWallView_MY7.h"
#import <WebKit/WebKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWKWebViewClient_MY7.h>
#import <GCPublic/QX9_GCViewControllerHelper_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import <MWUIKit/MWScrollLabel.h>
#import "AttributedStringCommon.h"




@interface QX9_GCHomeHeaderTVWallView_MY7 ()<MWScrollLabelDelegate>
/** webClient */
@property (nonatomic, strong) QX9_GCWKWebViewClient_MY7 *webClient;

@property (nonatomic, strong) UIImageView *bannerImgView;

@property (nonatomic ,strong) UIImageView *topHeadImgView;

@property (nonatomic ,strong) UIImageView *bottomImgView;

/** 气泡跑马灯 */
@property (nonatomic, strong) MWScrollLabel          *scrollLabel;

@property (nonatomic, strong) NSArray *models;

@end


@implementation QX9_GCHomeHeaderTVWallView_MY7


- (void)dealloc
{
    [self stopAnimation];
}

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        MWScrollLabelItem *items1 = MWScrollLabelItem.new;
        items1.asText = [self as];
        items1.text = [items1.asText string];
        
        MWScrollLabelItem *items2 = MWScrollLabelItem.new;
        items2.text = @"你好baby，藕粉～";
        
        MWScrollLabelItem *items3 = MWScrollLabelItem.new;
        items3.text = @"你是我的眼";
        
        self.models = @[items1,items2,items3];
        
        
        [self configNewSubView];
    }
    return self;
}

- (NSMutableAttributedString *)as
{
    
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@"飞奔的马车" font:GCFont_Semibold(14) textColor:[UIColor whiteColor] scale:NO];
    
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:@"送给了" font:GCFont_Semibold(14) textColor:[UIColor colorWithWhite:1 alpha:0.5] scale:NO];
    
    NSMutableAttributedString *as3 = [AttributedStringCommon textAttributedString:@"心平气和" font:GCFont_Semibold(14) textColor:[UIColor whiteColor] scale:NO];
    
    NSMutableAttributedString *as4 = [AttributedStringCommon textAttributedString:@"1个爱心飞船" font:GCFont_Semibold(14) textColor:[UIColor colorWithWhite:1 alpha:0.5] scale:NO];
    [as1 appendAttributedString:as2];
    [as1 appendAttributedString:as3];
    [as1 appendAttributedString:as4];
    
    
    
    return as1;
    
}


#pragma mark - lazy

- (UIImageView *)bannerImgView
{
    if(!_bannerImgView){
        _bannerImgView = UIImageView.new;
        _bannerImgView.image = [GCHomeModuleService imageNamed:@"home_tv_show"];
        _bannerImgView.userInteractionEnabled = YES;
        
    }
    return _bannerImgView;
}

- (UIImageView *)topHeadImgView
{
    if(!_topHeadImgView){
        _topHeadImgView = UIImageView.new;
        _topHeadImgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _topHeadImgView;
}

- (UIImageView *)bottomImgView
{
    if(!_bottomImgView){
        _bottomImgView = UIImageView.new;
        _bottomImgView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _bottomImgView;
}

/// 跑马灯文字
- (MWScrollLabel *)scrollLabel {
    if (!_scrollLabel) {
        _scrollLabel = MWScrollLabel.new;
        _scrollLabel.delegate = self;
       // _scrollLabel.insets = UIEdgeInsetsMake(4, 6, 9, 6);
        _scrollLabel.font = GCFont_Semibold(14);
        _scrollLabel.textColor = [UIColor whiteColor];
      
    }
    return _scrollLabel;
}




#pragma mark configUI

- (void)configNewSubView
{
    [self addSubview:self.bannerImgView];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pushToTVList)];
    [self addGestureRecognizer:tap];
    
    CGFloat width = Screen_W - 2*16;
    [self.bannerImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(width));
        make.height.equalTo(@(kHomeHeaderTVBannerH));
    }];
    
    CGFloat imgH = 30;
    
    [self.bannerImgView addSubview:self.bottomImgView];
    [self.bannerImgView addSubview:self.topHeadImgView];
    
    self.bottomImgView.layer.cornerRadius = imgH/2.0f;
    self.topHeadImgView.layer.cornerRadius = imgH/2.0f;
    
    [self.bottomImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.mas_centerY);
        make.right.equalTo(self.bannerImgView.mas_left).offset(80);
        make.width.height.equalTo(@(imgH));
    }];
    
    [self.topHeadImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.mas_centerY);
        make.right.equalTo(self.bottomImgView.mas_left).offset(10);
        make.width.height.equalTo(@(imgH));
    }];
    
    self.topHeadImgView.backgroundColor = [UIColor blueColor];
    self.bottomImgView.backgroundColor = [UIColor redColor];
    
    // 跑马灯滚动
    CGFloat scrollViewWidth = (width - 80-50);
    CGFloat scrollViewHeight = 50;
    CGFloat offsetY = (kHomeHeaderTVBannerH-scrollViewHeight)/2.0f;

    
    [self.bannerImgView addSubview:self.scrollLabel];
    self.scrollLabel.frame = CGRectMake(90, offsetY, scrollViewWidth, scrollViewHeight);
   // [self.scrollLabel startScroll];

}



- (void)pushToTVList
{
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeTVList]];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}



#pragma mark - 动画开始
- (void)startAnimation {
    if(self.models.count <= 0) return;
    [self.scrollLabel startScroll];
}

-(void)stopAnimation{  //结束动画
    if(_scrollLabel){
        [_scrollLabel endScroll];
    }
}

#pragma mark - MWScrollLabelDelegate


- (NSInteger)numberOfItemsInScrollLabel:(MWScrollLabel *)scrollLabel {
    return self.models.count;
}

- (MWScrollLabelItem *)scrollLabel:(MWScrollLabel *)scrollLabel itemForScrollAtIndex:(NSInteger)index {
    
    return  self.models[index];
}


#pragma mark -- UI---------- 以前的暂时不需要

// 刷新电视墙weburl
-(void)reloadWebview{
    //[self.webClient reloadWebViewWithUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeTVWall] currentVC:[QX9_GCViewControllerHelper_MY7 findCurrentShowingViewController]];
}
-(void)configSubviews{
   // [self webClient];
}
#pragma mark -- lazy
/*
- (QX9_GCWKWebViewClient_MY7 *)webClient {
    if (!_webClient) {
        _webClient = [[QX9_GCWKWebViewClient_MY7 alloc] init];
        _webClient.delegate = self;
        [self addSubview:_webClient.wkWebview];
        [_webClient.wkWebview mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _webClient;
}*/

#pragma mark - WebViewClientDelegate 代理
// 是否显示电视墙
/*
-(void)gc_webviewWithShowTvWall:(BOOL)showTvWall{
    if ([self.delegate respondsToSelector:@selector(homeHeaderTVWallViewWithShow:)]) {
        [self.delegate homeHeaderTVWallViewWithShow:showTvWall];
    }
}*/

@end
