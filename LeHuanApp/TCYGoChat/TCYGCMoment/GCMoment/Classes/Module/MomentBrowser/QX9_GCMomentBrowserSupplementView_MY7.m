//
//  GCMomentBrowserSupplementView.m
//  GCMoment
//
//  Created by HuanZheng on 2022/2/12.
//

#import "QX9_GCMomentBrowserSupplementView_MY7.h"
#import "QX9_GCMomentInteractView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "UIButton+Extension.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <YYCategories/NSObject+YYAddForKVO.h>

@interface QX9_GCMomentBrowserSupplementView_MY7()<UIGestureRecognizerDelegate>
//头部
@property (nonatomic, strong) UIView *headerView;
//返回按钮
@property (nonatomic, strong) UIButton *backBtn;
//标题
@property (nonatomic, strong) UILabel *titleLabel;
//右边按钮
@property (nonatomic, strong) UIButton *rightBtn;
//底部
@property (nonatomic, strong) UIView *footerView;
//心动按钮
@property (nonatomic, strong) UIButton *likeBtn;
//点赞
@property (nonatomic, strong) QX9_GCMomentInteractView_MY7 *praiseView;
//转发
@property (nonatomic, strong) QX9_GCMomentInteractView_MY7 *forwardView;

@end

@implementation QX9_GCMomentBrowserSupplementView_MY7

- (void)dealloc {
    [self removeObserverBlocks];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        //add subview
        [self addSubview:self.headerView];
        [self addSubview:self.footerView];
        [self.headerView addSubview:self.backBtn];
        [self.headerView addSubview:self.titleLabel];
        [self.headerView addSubview:self.rightBtn];
        [self.footerView addSubview:self.pageControl];
        [self.footerView addSubview:self.likeBtn];
        [self.footerView addSubview:self.praiseView];
        [self.footerView addSubview:self.forwardView];
        //layout
        [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.mas_equalTo(0);
            make.height.mas_equalTo(44);
            make.top.mas_equalTo(StatusBar_H);
        }];
        [self.footerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.bottom.right.mas_equalTo(0);
            make.height.mas_equalTo(SafeArea_H + 85);
        }];
        [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.centerY.mas_equalTo(0);
        }];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(50);
            make.right.mas_equalTo(-50);
            make.centerY.mas_equalTo(0);
        }];
        [self.rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.centerY.mas_equalTo(0);
        }];
        [self.pageControl mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.mas_equalTo(0);
            make.top.mas_equalTo(13);
            make.height.mas_equalTo(6);
        }];
        [self.likeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(217, 44));
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(35);
        }];
        [self.praiseView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(22);
            make.width.mas_greaterThanOrEqualTo(49);
            make.centerY.equalTo(self.likeBtn.mas_centerY);
            make.left.equalTo(self.likeBtn.mas_right).offset(29);
        }];
        [self.forwardView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(49, 22));
            make.centerY.equalTo(self.likeBtn.mas_centerY);
            make.left.mas_equalTo(self.praiseView.mas_right).offset(20);
        }];
        @weakify(self);
        [self addObserverBlockForKeyPath:GCKeyPath(self, showSubViews) block:^(id  _Nonnull obj, id  _Nonnull oldVal, NSNumber *  _Nonnull newVal) {
            @strongify(self);
            dispatch_async(dispatch_get_main_queue(), ^{
                if (newVal.boolValue) {
                    [self show];
                } else {
                    [self hide];
                }
            });
        }];
    }
    return self;
}

/// 显示
- (void)show {
    [UIView animateWithDuration:0.2 animations:^{
        self.footerView.alpha = 1;
        self.headerView.alpha = 1;
    }];
}

/// 隐藏
- (void)hide {
    [UIView animateWithDuration:0.2 animations:^{
        self.footerView.alpha = 0;
        self.headerView.alpha = 0;
    }];
}

//更新点赞状态
- (void)updateWithPraiseNum:(NSUInteger)praiseNum
                  isPraised:(BOOL)isPraised
                    pageNum:(NSUInteger)pageNum
                      liked:(BOOL)liked
                showLikeBtn:(BOOL)showLikeBtn {
    GCMomentInteracViewModel *viewModel = [GCMomentInteracViewModel new];
    viewModel.type = GCMomentInteractTypePreviewPraise;
    viewModel.isHighlight = isPraised;
    if (praiseNum <= 0) {
        viewModel.countStr = @"";
    } else if (praiseNum < 10000) {
        viewModel.countStr = @(praiseNum).stringValue;
    } else {
        viewModel.countStr = [NSString stringWithFormat:@"%.1f万", praiseNum / 10000.0];
    }
    @weakify(self);
    viewModel.clickHandler = ^{
        @strongify(self);
        !self.praiseActionHandler ?: self.praiseActionHandler();
    };
    [self.praiseView reloadWithViewModel:viewModel];
    self.pageControl.numberOfPages = pageNum;
    self.showSubViews = YES;
    if (liked) {
        [self.likeBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_preview_gochat"] forState:UIControlStateNormal];
        [self.likeBtn setTitle:@"私信" forState:UIControlStateNormal];
        self.likeBtn.backgroundColor = [UIColor colorWithHexString:@"#2C7AEF" alpha:0.25];
    } else {
        [self.likeBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_preview_heart"] forState:UIControlStateNormal];
        [self.likeBtn setTitle:@"搭讪" forState:UIControlStateNormal];
        self.likeBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
    }
    self.likeBtn.hidden = !showLikeBtn;
}

#pragma mark - Action

//返回按钮事件
- (void)backAction {
    !self.backActionHandler ?: self.backActionHandler();
}

//右边按钮事件
- (void)rightAction {
    !self.rightActionHandler ?: self.rightActionHandler();
}

//心动事件
- (void)likeAction {
    !self.likeActionHandler ?: self.likeActionHandler();
}

- (UIView *)hitTest:(CGPoint)point withEvent:(UIEvent *)event {
    CGPoint convertPoint = [self convertPoint:point toView:self.headerView];
    if ([self.headerView pointInside:convertPoint withEvent:event]) return [self.headerView hitTest:convertPoint withEvent:event];
    convertPoint = [self convertPoint:point toView:self.footerView];
    if ([self.footerView pointInside:convertPoint withEvent:event]) return [self.footerView hitTest:convertPoint withEvent:event];
    return nil;
}

#pragma mark - Getter

- (UIView *)headerView {
    if (!_headerView) {
        _headerView = [[UIView alloc] init];
        _headerView.backgroundColor = UIColor.clearColor;
    }
    return _headerView;
}

- (UIButton *)backBtn {
    if (!_backBtn) {
        _backBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"] forState:UIControlStateNormal];
        [_backBtn setImageEdgeInsets:UIEdgeInsetsMake(4, 4, 4, 4)];
        [_backBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _backBtn;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = UIColor.whiteColor;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UIButton *)rightBtn {
    if (!_rightBtn) {
        _rightBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_rightBtn setImage:[GCModuleService imageNamed:@"icon_more_white"] forState:UIControlStateNormal];
        [_rightBtn setImageEdgeInsets:UIEdgeInsetsMake(4, 4, 4, 4)];
        [_rightBtn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _rightBtn;
}

- (UIView *)footerView {
    if (!_footerView) {
        _footerView = [[UIView alloc] init];
        _footerView.backgroundColor = UIColor.clearColor;
    }
    return _footerView;
}

- (UIPageControl *)pageControl {
    if (!_pageControl) {
        _pageControl = [[UIPageControl alloc] init];
        _pageControl.pageIndicatorTintColor = [UIColor colorWithHexString:@"#6D6F76"];
        _pageControl.currentPageIndicatorTintColor = UIColor.whiteColor;
        _pageControl.numberOfPages = 1;
    }
    return _pageControl;
}

- (UIButton *)likeBtn {
    if (!_likeBtn) {
        _likeBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_likeBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_preview_heart"] forState:UIControlStateNormal];
        [_likeBtn setTitle:@"搭讪" forState:UIControlStateNormal];
        [_likeBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _likeBtn.titleLabel.font = GCFont_Regular(16);
        _likeBtn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _likeBtn.layer.cornerRadius = 10.0f;
        _likeBtn.layer.masksToBounds = YES;
        [_likeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:4];
        [_likeBtn addTarget:self action:@selector(likeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _likeBtn;
}

- (QX9_GCMomentInteractView_MY7 *)praiseView {
    if (!_praiseView) {
        _praiseView = [[QX9_GCMomentInteractView_MY7 alloc] init];
    }
    return _praiseView;
}

- (QX9_GCMomentInteractView_MY7 *)forwardView {
    if (!_forwardView) {
        _forwardView = [[QX9_GCMomentInteractView_MY7 alloc] init];
        GCMomentInteracViewModel *viewModel = [GCMomentInteracViewModel new];
        viewModel.type = GCMomentInteractTypePreviewForward;
        @weakify(self);
        viewModel.clickHandler = ^{
            @strongify(self);
            !self.forwardActionHandler ?: self.forwardActionHandler();
        };
        [_forwardView reloadWithViewModel:viewModel];
    }
    return _forwardView;
}

@end
