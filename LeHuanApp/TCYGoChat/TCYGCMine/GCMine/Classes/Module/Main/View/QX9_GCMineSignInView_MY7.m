//
//  GCMineSignInView.m
//  GCMine
//
//  Created by mac on 2022/8/29.
//

#import "QX9_GCMineSignInView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import "QX9_GCSignInTaskListModel_MY7.h"
#import "QX9_GCMineSignInSubIconView_MY7.h"
@interface QX9_GCMineSignInView_MY7()
/// 容器视图
@property (strong, nonatomic) UIView   *containerView;
///
@property (strong, nonatomic) UIView   *topView;

@property (strong, nonatomic) UILabel  *titleLb;

@property (strong, nonatomic) UIButton *signBtn;
///
@property (strong, nonatomic) UIView   *signItemView;

@property (strong, nonatomic) UIProgressView *progressView;

@property (strong, nonatomic) UIImageView    *progressDot;

@property (strong, nonatomic) UIView         *bottomView;

@property (strong, nonatomic) QX9_GCSignInTaskListModel_MY7 *model;
///tap
@property (strong, nonatomic) UITapGestureRecognizer *tapGes;
@end

@implementation QX9_GCMineSignInView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupSubViews];
    }
    return self;
}

#pragma mark - 配置UI
- (void)setupSubViews {
    self.backgroundColor = UIColor.clearColor;
    [self addSubview:self.containerView];
    [self.containerView addSubview:self.topView];
    [self.topView addSubview:self.titleLb];
    [self.topView addSubview:self.signBtn];
    [self.containerView addSubview:self.signItemView];
    [self.containerView addSubview:self.progressView];
    [self.containerView addSubview:self.progressDot];
    [self.containerView addSubview:self.bottomView];
    [self setupLayout];
}

#pragma mark - UI布局
- (void)setupLayout {
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self).insets(UIEdgeInsetsMake(0, 0, 0, 0));
    }];
    
    [self.topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.right.offset(0);
        make.height.mas_equalTo(26);
    }];
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.offset(7);
    }];
    
    [self.signBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-12);
        make.top.offset(5);
        make.size.mas_equalTo(CGSizeMake(39, 15));
    }];
    
    [self.signItemView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-13);
        make.left.offset(13);
        make.top.equalTo(self.topView.mas_bottom).offset(0);
        make.height.mas_equalTo(33);
    }];
    
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-13);
        make.left.offset(13);
        make.top.equalTo(self.signItemView.mas_bottom).offset(5);
        make.height.mas_equalTo(2);
    }];
    
    [self.progressDot mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.progressView.mas_left);
        make.centerY.equalTo(self.progressView);
        make.size.mas_equalTo(CGSizeMake(5, 5));
    }];
    
    [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-13);
        make.left.offset(13);
        make.top.equalTo(self.progressView.mas_bottom).offset(2);
        make.bottom.offset(0);
    }];
}

// 加载数据
- (void)attachData:(QX9_GCSignInTaskListModel_MY7 *)data {
    
    if (data == self.model) {
        return;
    }
    self.model = data;
    
    [self.signItemView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    [self.bottomView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];

    NSMutableArray *mArySign = [[NSMutableArray alloc]initWithCapacity:data.rewards.count];
    NSMutableArray *mAryDay = [[NSMutableArray alloc]initWithCapacity:data.rewards.count];

    NSInteger signDays = data.signDays;
    //今天是签到任务的第几天（不管有没有签到）
    NSInteger today = data.today?signDays:signDays+1;
    __block NSInteger idxEmpy = -1;
    [data.rewards enumerateObjectsUsingBlock:^(GCSignInTaskItem * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        BOOL isSigned = obj.day <= signDays;
        ///是否可点击和展示动画效果
        BOOL isInteraction = (obj.day == today) && !data.today;
        QX9_GCMineSignInSubIconView_MY7 *subIconView = [self createSignItemViews:obj isSigned:isSigned isAnimation:isInteraction];
        
        if (isInteraction) {
            subIconView.userInteractionEnabled = YES;
            [subIconView addGestureRecognizer:self.tapGes];
        }
        [self.signItemView addSubview:subIconView];
        [mArySign addObject:subIconView];
        [subIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(self.signItemView);
        }];
        
        UILabel *lb = [self createDayLables:[NSString stringWithFormat:@"第%d天",obj.day]];
        lb.textAlignment = NSTextAlignmentCenter;
        [mAryDay addObject:lb];
        [self.bottomView addSubview:lb];
        [lb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(self.bottomView);
        }];
        if (obj.day == today) {
            idxEmpy = idx;
            if (idxEmpy>6) {
                idxEmpy = 6;
            }
        }
    }];
    
    [mArySign mas_distributeViewsAlongAxis:(MASAxisTypeHorizontal) withFixedSpacing:0 leadSpacing:0 tailSpacing:0];
    [mAryDay mas_distributeViewsAlongAxis:(MASAxisTypeHorizontal) withFixedSpacing:0 leadSpacing:0 tailSpacing:0];
    
//    CGFloat left = ((self.width/data.rewards.count) - 26)/2;
//    [self.progressView mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.right.offset(-(left));
//        make.left.offset(left);
//        make.top.equalTo(self.signItemView.mas_bottom).offset(5);
//        make.height.mas_equalTo(2);
//    }];
    
    CGFloat selfWidth = Screen_W-32;
    CGFloat itemWidth = (selfWidth-26)/(data.rewards.count>0?data.rewards.count:7);
    CGFloat progressViewWidth = selfWidth-26;
    CGFloat progress = itemWidth/2/progressViewWidth+idxEmpy*(itemWidth/progressViewWidth);
    if (idxEmpy == -1) {
        progress = 0.0;
    }
    self.progressView.progress = progress;
    [self.progressDot mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(13 + progressViewWidth*progress-2.5);
        make.centerY.equalTo(self.progressView);
        make.size.mas_equalTo(CGSizeMake(5, 5));
    }];
    
    if (data.today) {
        [self.signBtn makeTitle:@"已签到"];
        self.signBtn.alpha = 0.3;
        self.signBtn.userInteractionEnabled = NO;
    }else{
        [self.signBtn makeTitle:@"签到"];
        self.signBtn.alpha = 1.0;
        self.signBtn.userInteractionEnabled = YES;
    }
}

/// 创建签到信息itemView
- (QX9_GCMineSignInSubIconView_MY7 *)createSignItemViews:(GCSignInTaskItem *)obj isSigned:(BOOL)isSigned isAnimation:(BOOL)isAnim{
    QX9_GCMineSignInSubIconView_MY7 *view = [[QX9_GCMineSignInSubIconView_MY7 alloc] init];
    [view attachData:obj isSigned:isSigned isAnimation:isAnim];
    return view;
}

/// 创建天数标签
- (UILabel *)createDayLables:(NSString *)dayString {
    UILabel *lb = [[[[UILabel alloc] init] makeTextColor:[UIColor colorWithHexString:@"B6B7BA"]] makeFont:GCFont_Regular(11)];
    lb.text = dayString;
    return lb;
}

- (void)tapSign:(UITapGestureRecognizer *)tap {
    !self.signButtonClick?:self.signButtonClick();
}

#pragma mark - lazy
- (UIView *)containerView {
    if (!_containerView) {
        _containerView = [[UIView alloc]init];
        _containerView.backgroundColor = UIColor.whiteColor;
        GCViewRadius(_containerView, 10);
    }
    return _containerView;
}

- (UIView *)topView {
    if (!_topView) {
        _topView = [[UIView alloc]init];
    }
    return _topView;
}

- (UILabel *)titleLb {
    if (!_titleLb) {
        _titleLb = [[[UILabel alloc]init] makeFont:GCFont_Regular(12)];
        _titleLb.text = @"签到有礼";
    }
    return _titleLb;
}

- (UIButton *)signBtn {
    if (!_signBtn) {
        _signBtn = [[[[[UIButton buttonWithType:(UIButtonTypeCustom)] makeTitleFont:GCFont_Regular(10)] makeTitle:@"签到"] makeTitleColor:UIColor.whiteColor] makeBackgroundColor:GCColor_Main];
        WeakSelf(self);
        [_signBtn handleControlEvent:(UIControlEventTouchUpInside) withBlock:^{
            !weakself.signButtonClick?:weakself.signButtonClick();
        }];
        GCViewRadius(_signBtn, 7.5);
    }
    return _signBtn;
}

- (UIView *)signItemView {
    if (!_signItemView) {
        _signItemView = [[UIView alloc]init];
    }
    return _signItemView;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc]init];
        _progressView.trackTintColor = [UIColor colorWithHexString:@"E6E6E6"];
        _progressView.progressTintColor = [UIColor colorWithHexString:@"F0D22C"];
    }
    return _progressView;
}

- (UIImageView *)progressDot {
    if (!_progressDot) {
        _progressDot = [[UIImageView alloc] init];
        _progressDot.backgroundColor = [UIColor colorWithHexString:@"F0D22C"];
        GCViewRadius(_progressDot, 2.5);
    }
    return _progressDot;
}

- (UIView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[UIView alloc] init];
    }
    return _bottomView;
}


- (UITapGestureRecognizer *)tapGes {
    if (!_tapGes) {
        _tapGes = [[UITapGestureRecognizer alloc]initWithTarget:self action:@selector(tapSign:)];
    }
    return _tapGes;
}

- (void)dealloc {
    NSLog(@"♻️♻️ %@",NSStringFromClass([self class]));
}

@end


