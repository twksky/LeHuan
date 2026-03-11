//
//  GCChatWishGuideView.m
//  GCIM
//

#import "GCChatWishGuideView.h"
#import <GCPublic/GCPublic.h>
#import <Masonry/Masonry.h>
//#import <GCGift/GCGiftModuleService.h>
#import <QuartzCore/QuartzCore.h>
#import "QX9_GCDataUtils_MY7.h"
#import "GCApplicationProxy.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface GCChatWishGuideView ()

@property (nonatomic, strong) UIView *overMaskView;
@property (nonatomic, strong) UIImageView *tipsBgImageView;
@property (nonatomic, strong) UILabel *tipsLabel;
@property (nonatomic, strong) UIImageView *fingerImageView;
@property (nonatomic, strong) UIView *circleView;
@property (nonatomic, strong) CAShapeLayer *maskShapeLayer;

@end

@implementation GCChatWishGuideView

+ (void)showInView:(UIView *)superView
             scene:(GCChatWishGuideScene)scene targetId:(int64_t)targetId {
    if (!superView) { return; }
    
    // 避免重复添加
    for (UIView *sub in superView.subviews) {
        if ([sub isKindOfClass:[GCChatWishGuideView class]]) {
            return;
        }
    }
    
    GCChatWishGuideView *guide = [[GCChatWishGuideView alloc] initWithScene:scene];
    guide.targetId = targetId;
    guide.frame = superView.bounds;
    [superView addSubview:guide];
    
    guide.alpha = 0.0;
    guide.tipsBgImageView.transform = CGAffineTransformMakeScale(0.9, 0.9);
    guide.fingerImageView.transform = CGAffineTransformMakeScale(0.9, 0.9);
    
    [UIView animateWithDuration:0.25
                          delay:0
                        options:UIViewAnimationOptionCurveEaseInOut
                     animations:^{
        guide.alpha = 1.0;
        guide.tipsBgImageView.transform = CGAffineTransformIdentity;
        guide.fingerImageView.transform = CGAffineTransformIdentity;
    } completion:nil];
    
    NSDictionary *ext = @{@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_guide_start_click rtcExt:ext targetId:0];
    
}

- (instancetype)initWithScene:(GCChatWishGuideScene)scene {
    self = [super initWithFrame:CGRectZero];
    if (self) {
        [self setupSubviewsWithScene:scene];
    }
    return self;
}

- (void)setupSubviewsWithScene:(GCChatWishGuideScene)scene {
    self.backgroundColor = [UIColor clearColor];
    
    // 半透明遮罩
    self.overMaskView = [[UIView alloc] init];
    self.overMaskView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.45];
    [self addSubview:self.overMaskView];
    [self.overMaskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];

    // 点击引导层：仅当点击在挖空圆圈区域时才关闭
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self
                                                                           action:@selector(handleTap:)];
    [self addGestureRecognizer:tap];
    
    // 引导气泡背景（180 x 80）
    self.tipsBgImageView = [[UIImageView alloc] init];
    self.tipsBgImageView.userInteractionEnabled = YES;
    self.tipsBgImageView.image = [GCIMModuleService imageNamed:@"yindao_bg_tips"];
    [self addSubview:self.tipsBgImageView];
    
    // 文案
    self.tipsLabel = [[UILabel alloc] init];
    self.tipsLabel.numberOfLines = 0;
    self.tipsLabel.textColor = UIColor.whiteColor;
    // 字体 12
    if (@available(iOS 8.2, *)) {
        self.tipsLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    } else {
        self.tipsLabel.font = [UIFont systemFontOfSize:12];
    }
    
    // 不同性别的默认文案
    switch (scene) {
//        case GCChatWishGuideSceneFemale:
//            self.tipsLabel.text = @"新功能！目前5421位男性都在用，靠它拉满亲密度，和她互动就点心愿单～";
//            break;
//        case GCChatWishGuideSceneMale:
//            self.tipsLabel.text = @"新功能！7549位女生正在使用，平均收益达5000积分，点心愿单赚积分～";
//            break;
        case GCChatWishGuideSceneMale:
            self.tipsLabel.text = @"新功能！目前5421位男性都在用，靠它拉满亲密度，和她互动就点心愿单～";
            break;
        case GCChatWishGuideSceneFemale:
            self.tipsLabel.text = @"新功能！7549位女生正在使用，平均收益达5000积分，点心愿单赚积分～";
            break;
    }
    
    [self.tipsBgImageView addSubview:self.tipsLabel];
    
    // 圆圈区域（用于定位挖空和手指的位置）
    self.circleView = [[UIView alloc] init];
    self.circleView.backgroundColor = [UIColor clearColor];
    self.circleView.layer.cornerRadius = 22.0;
    [self addSubview:self.circleView];
    
    // 手指图片
    self.fingerImageView = [[UIImageView alloc] init];
    self.fingerImageView.userInteractionEnabled = NO;
    self.fingerImageView.image = [GCIMModuleService imageNamed:@"yindao_finger"];
    [self addSubview:self.fingerImageView];
    
    // 布局：整体靠近底部中间，圆圈 + 手指指向心愿单按钮
    [self.circleView mas_makeConstraints:^(MASConstraintMaker *make) {
        // 整体再往左 10（原来是 -70，这里改为 -80）
        make.centerX.equalTo(self.mas_centerX).offset(-80);
        make.bottom.equalTo(self.mas_bottom).offset(-36);      // 向下贴近工具栏
        make.width.height.mas_equalTo(44.0);
    }];
    
    [self.tipsBgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        // 在圆圈基础上向右 40（原来是 60，这里减去 20）
        make.centerX.equalTo(self.circleView.mas_centerX).offset(40);
        make.bottom.equalTo(self.circleView.mas_top).offset(-12);
        make.width.mas_equalTo(180);
        make.height.mas_equalTo(80);
    }];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.tipsBgImageView.mas_centerY).offset(-5); // 居中向上 5 像素
        make.left.equalTo(self.tipsBgImageView.mas_left).offset(12);
        make.right.equalTo(self.tipsBgImageView.mas_right).offset(-12);
    }];
    
    [self.fingerImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.circleView.mas_centerY).offset(12);
        make.left.equalTo(self.circleView.mas_right).offset(-6);
    }];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
    // 更新遮罩层的“挖空”效果，让圆圈中间看到底部真正的图标
    if (!self.overMaskView || !self.circleView) { return; }
    
    // 整个视图的矩形
    UIBezierPath *path = [UIBezierPath bezierPathWithRect:self.bounds];
    
    // 计算圆圈在当前视图坐标系中的中心和半径
    CGPoint circleCenter = [self.circleView.superview convertPoint:self.circleView.center
                                                            toView:self];
    CGFloat radius = self.circleView.bounds.size.width * 0.5 + 4.0; // 比边框略大一点，保证完全挖空
    
    UIBezierPath *circlePath = [UIBezierPath bezierPathWithArcCenter:circleCenter
                                                               radius:radius
                                                           startAngle:0
                                                             endAngle:2 * M_PI
                                                            clockwise:YES];
    
    [path appendPath:circlePath];
    
    if (!self.maskShapeLayer) {
        self.maskShapeLayer = [CAShapeLayer layer];
        self.maskShapeLayer.fillRule = kCAFillRuleEvenOdd; // 使用奇偶填充规则，实现中间挖空
    }
    self.maskShapeLayer.path = path.CGPath;
    self.overMaskView.layer.mask = self.maskShapeLayer;
}

- (void)handleTap:(UITapGestureRecognizer *)tap {
    CGPoint point = [tap locationInView:self];
    
    // 计算当前挖空圆圈的中心和半径，与 layoutSubviews 中保持一致
    CGPoint circleCenter = [self.circleView.superview convertPoint:self.circleView.center
                                                            toView:self];
    CGFloat radius = self.circleView.bounds.size.width * 0.5 + 4.0;
    
    CGFloat dx = point.x - circleCenter.x;
    CGFloat dy = point.y - circleCenter.y;
    CGFloat distance = sqrt(dx * dx + dy * dy);
    
    // 只有点击在挖空圆圈范围内才关闭引导，其它区域点击无效（但会被遮罩拦截）
    if (distance <= radius) {
        [self dismiss];
    }
}

- (void)dismiss {
    [UIView animateWithDuration:0.2
                     animations:^{
        self.alpha = 0.0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
    
    NSInteger wish_tab = 1;
    //打开心愿单
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (!MWCache.globalConfig.wishOpen) {
        MWToast.showMsg(@"心愿功能已下线");
        return;
    }
    NSDictionary *ext = @{@"entranceType":@(1)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:self.targetId];
    NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeWish uid:self.targetId wish_tab:wish_tab pos:6];
    UIViewController * wishVC = [GCModuleService getWkWebViewControllerWihtUrl:wishurl];
    if (wishurl.length && self.viewController) {
        [GoChat.currentVc.navigationController pushViewController:wishVC animated:YES];
    }
    
}

@end


