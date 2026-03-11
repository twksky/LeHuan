//
//  GCShitiGiftPiaoPingView.m
//  GCGift
//
//  Created by twksky on 2025/11/11.
//

#import "GCShitiGiftPiaoPingView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>

// 飘屏高度
static const CGFloat kPiaoPingHeight = 71.0f;
// 飘屏宽度
static const CGFloat kPiaoPingWidth = 294.0f;
// 动画持续时间
static const NSTimeInterval kAnimationDuration = 3.0f;

@interface GCShitiGiftPiaoPingView ()

@property (nonatomic, strong) UIImageView *piaoBG;
@property (nonatomic, strong) UIImageView *piaoHead;
@property (nonatomic, strong) UIImageView *piaoGift;
@property (nonatomic, strong) UILabel *piaoLabel;
@property (nonatomic, strong) GCGiftModel *model;

@end

@implementation GCShitiGiftPiaoPingView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
    // 背景图片
    self.piaoBG = [[UIImageView alloc] init];
    self.piaoBG.image = [GCGiftModuleService imageNamed:@"gift_shiti_piaoping_bg"];
    self.piaoBG.contentMode = UIViewContentModeScaleToFill;
    self.piaoBG.clipsToBounds = YES;
    [self addSubview:self.piaoBG];
    
    // 用户头像
    self.piaoHead = [[UIImageView alloc] init];
    self.piaoHead.contentMode = UIViewContentModeScaleAspectFill;
    self.piaoHead.clipsToBounds = YES;
    self.piaoHead.layer.cornerRadius = 12.0f;
    self.piaoHead.backgroundColor = [UIColor clearColor];
    [self addSubview:self.piaoHead];
    
    // 文字标签
    self.piaoLabel = [[UILabel alloc] init];
    self.piaoLabel.font = GCFont_Medium(11);
    self.piaoLabel.textColor = [UIColor whiteColor];
    self.piaoLabel.numberOfLines = 1;
    [self addSubview:self.piaoLabel];
    
    // 礼物图片
    self.piaoGift = [[UIImageView alloc] init];
    self.piaoGift.contentMode = UIViewContentModeScaleAspectFit;
    self.piaoGift.clipsToBounds = YES;
    self.piaoGift.backgroundColor = [UIColor clearColor];
    self.piaoGift.layer.cornerRadius = 12;
    [self addSubview:self.piaoGift];
    
    // 设置约束 - 先设置背景
    [self.piaoBG mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    // 设置头像约束
    [self.piaoHead mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(20);
        make.centerY.equalTo(self);
        make.width.height.mas_equalTo(24);
    }];
    
    // 设置文字标签约束
    [self.piaoLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.piaoHead.mas_right).offset(12);
        make.centerY.equalTo(self);
    }];
    
    // 设置礼物图片约束 - 贴在 piaoLabel 后面，但离右边至少 50pt
    [self.piaoGift mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.piaoLabel.mas_right).offset(8);
        make.right.lessThanOrEqualTo(self).offset(-50);
        make.centerY.equalTo(self);
        make.width.height.mas_equalTo(24);
    }];
    
    // 设置文字标签的压缩优先级，确保在空间不足时可以压缩文字
    [self.piaoLabel setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
}

- (void)configureWithModel:(GCGiftModel *)model {
    self.model = model;
    
    // 设置用户头像
    if (model.avatar && model.avatar.length > 0) {
        [self.piaoHead sd_setImageWithURL:[NSURL URLWithString:[model.avatar gc_imageUrlWithQuality:40]]
                          placeholderImage:nil];
    } else {
        self.piaoHead.image = PlaceholderImage_Default;
    }
    
    // 设置文字（用户名 + 送出 + 祝福语）
    NSString *userName = model.nickname ?: @"用户";
    NSString *message = model.greeting ?: @"";
    NSString *text = @"";
    if (message.length > 0) {
        text = [NSString stringWithFormat:@"%@ 送出 %@", userName, message];
    } else {
        text = [NSString stringWithFormat:@"%@ 送出", userName];
    }
    text = model.nickname;
    self.piaoLabel.text = text;
    
    // 设置礼物图片
    if (model.giftUrl && model.giftUrl.length > 0) {
        [self.piaoGift sd_setImageWithURL:[NSURL URLWithString:[model.giftUrl gc_imageUrlWithQuality:40]]
                         placeholderImage:nil];
    } else {
        self.piaoGift.image = PlaceholderImage_Default;
    }
}


#pragma mark - Public Methods

+ (void)showPiaoPingWithModels:(NSArray<GCGiftModel *> *)models inView:(UIView *)superView {
    if (!models || models.count == 0 || !superView) {
        return;
    }
    
    // 创建容器视图来管理所有飘屏
    UIView *containerView = [[UIView alloc] initWithFrame:superView.bounds];
    containerView.backgroundColor = [UIColor clearColor];
    containerView.userInteractionEnabled = NO; // 不拦截触摸事件
    [superView addSubview:containerView];
    
    // 飘屏显示位置（Y坐标）
    CGFloat y = 100; // 从顶部100的位置开始，可以根据需要调整
    
    // 为每个模型创建一个飘屏视图，依次显示
    [self showNextPiaoPingWithModels:models 
                               atIndex:0 
                                    y:y 
                         containerView:containerView 
                              superView:superView];
}

+ (void)showNextPiaoPingWithModels:(NSArray<GCGiftModel *> *)models 
                            atIndex:(NSInteger)index 
                                 y:(CGFloat)y 
                      containerView:(UIView *)containerView 
                           superView:(UIView *)superView {
    if (index >= models.count) {
        // 所有飘屏都显示完毕，移除容器视图
        [containerView removeFromSuperview];
        return;
    }
    
    GCGiftModel *model = models[index];
    
    GCShitiGiftPiaoPingView *piaoPingView = [[GCShitiGiftPiaoPingView alloc] initWithFrame:CGRectMake(0, 0, kPiaoPingWidth, kPiaoPingHeight)];
    [piaoPingView configureWithModel:model];
    [containerView addSubview:piaoPingView];
    
    // 设置初始位置：在屏幕右侧外
    CGFloat startX = CGRectGetWidth(superView.bounds);
    piaoPingView.frame = CGRectMake(startX, y, kPiaoPingWidth, kPiaoPingHeight);
    piaoPingView.alpha = 0;
    
    // 从右往左移动并淡入
    [UIView animateWithDuration:0.5f animations:^{
        piaoPingView.alpha = 1.0;
        piaoPingView.frame = CGRectMake((CGRectGetWidth(superView.bounds) - kPiaoPingWidth) / 2.0, y, kPiaoPingWidth, kPiaoPingHeight);
    } completion:^(BOOL finished) {
        // 停留一段时间后继续向左移动并淡出
        [UIView animateWithDuration:0.5f delay:kAnimationDuration options:UIViewAnimationOptionCurveEaseInOut animations:^{
            piaoPingView.frame = CGRectMake(-kPiaoPingWidth, y, kPiaoPingWidth, kPiaoPingHeight);
            piaoPingView.alpha = 0;
        } completion:^(BOOL finished) {
            [piaoPingView removeFromSuperview];
            
            // 显示下一个飘屏
            [self showNextPiaoPingWithModels:models 
                                     atIndex:index + 1 
                                          y:y 
                               containerView:containerView 
                                   superView:superView];
        }];
    }];
}

@end
