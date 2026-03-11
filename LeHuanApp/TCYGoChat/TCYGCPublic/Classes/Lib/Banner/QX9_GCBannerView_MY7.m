//
//  GCBannerView.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/3.
//

#import "QX9_GCBannerView_MY7.h"
#import <SDCycleScrollView/SDCycleScrollView.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCPageControl_MY7.h"
#import "GCGlobalJumpService.h"

@interface QX9_GCBannerView_MY7 ()<SDCycleScrollViewDelegate>
/// 轮播图片
@property (nonatomic, strong) SDCycleScrollView * scrImgV;
/// 分页
@property (nonatomic, strong) QX9_GCPageControl_MY7 *pageCtl;

@end

@implementation QX9_GCBannerView_MY7

- (void)setModel:(GCBannerListModel *)model {
    _model = model;
    NSArray * imgUrls = [self.model.banners valueForKeyPath:GCKeyPath(GCBannerItem.new, pic)];
    self.scrImgV.imageURLStringsGroup = imgUrls;
    self.pageCtl.numberOfPages = imgUrls.count;
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    [self addSubview:self.scrImgV];
    [self.scrImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    [self addSubview:self.pageCtl];
    [self.pageCtl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-10);
        make.bottom.mas_equalTo(-5);
        make.left.mas_equalTo(10);
        make.height.mas_equalTo(7);
    }];
}
#pragma mark - SDCycleScrollViewDelegate
//点击响应
- (void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didSelectItemAtIndex:(NSInteger)index
{
    if (self.bannerClickBlk) {
        !self.bannerClickBlk?:self.bannerClickBlk(index, self.model.banners[index]);
    } else {
        GCBannerItem * item = self.model.banners[index];
        GCGlobalJumpType jumpType = item.jumpType == 1 ? GCGlobalJumpTypeNative : GCGlobalJumpTypeH5;
        GCGlobalJumpModel *model = [GCGlobalJumpModel.new initWithJumpType:jumpType jumpUrl:item.jumpUrl exParam:nil];
        [GCGlobalJumpService jumpWithModel:model];
    }
}

// 滚动到第几张图回调
- (void)cycleScrollView:(SDCycleScrollView *)cycleScrollView didScrollToIndex:(NSInteger)index
{
    self.pageCtl.currentPage = index;
}

#pragma mark- Getting
- (SDCycleScrollView *)scrImgV {
    if (!_scrImgV) {
        _scrImgV = [SDCycleScrollView cycleScrollViewWithFrame:CGRectMake(0, 0, Screen_W, ceilf(Screen_W*300/375)) delegate:self placeholderImage:PlaceholderImage_Default];
        _scrImgV.pageControlStyle = SDCycleScrollViewPageContolStyleNone;
        _scrImgV.scrollDirection = UICollectionViewScrollDirectionHorizontal;
        _scrImgV.bannerImageViewContentMode = UIViewContentModeScaleAspectFill;
        _scrImgV.backgroundColor = GCColor_Background;
        _scrImgV.autoScrollTimeInterval = 3;
    }
    return _scrImgV;
}

- (QX9_GCPageControl_MY7 *)pageCtl {
    if (!_pageCtl) {
        _pageCtl = [[QX9_GCPageControl_MY7 alloc] init];
        _pageCtl.hidesForSinglePage = YES;
        _pageCtl.dotSize = CGSizeMake(12, 7);
        _pageCtl.padding = -1;
        _pageCtl.dotImage = [GCModuleService imageNamed:@"banner_page_normal"];
        _pageCtl.currentDotImage = [GCModuleService imageNamed:@"banner_page_select"];
        _pageCtl.useImage = YES;
        _pageCtl.alignment = GCPageControlAlignmentRight;
    }
    return _pageCtl;
}

@end
