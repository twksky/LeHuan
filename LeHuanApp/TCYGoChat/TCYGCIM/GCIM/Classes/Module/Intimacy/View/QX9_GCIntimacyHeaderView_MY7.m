//
//  GCIntimacyHeaderView.m
//  GCIM
//
//  Created by 无涯 on 2022/8/3.
//

#import "QX9_GCIntimacyHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import "QX9_GCIntimacyModel_MY7.h"
@interface QX9_GCIntimacyHeaderView_MY7()
///容器视图
@property (strong, nonatomic) UIView       *containerView;
///等级标签
@property (nonatomic, strong) UILabel      *levelLb;
///亲密度值标签
@property (nonatomic, strong) UILabel      *valueLb;
///爱心图标
@property (nonatomic, strong) UIImageView  *loveImgView;
///爱心等级标签
@property (nonatomic, strong) UILabel      *littleLevelLb;

///进度条
@property (nonatomic, strong) UIProgressView *progressView;

@end

@implementation QX9_GCIntimacyHeaderView_MY7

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
    [self addSubview:self.containerView];
    [self.containerView addSubview:self.levelLb];
    [self.containerView addSubview:self.valueLb];
    [self.containerView addSubview:self.loveImgView];
    [self.containerView addSubview:self.littleLevelLb];
    [self.containerView addSubview:self.helpBtn];
    [self.containerView addSubview:self.progressView];
    
    [self setupLayout];
}

#pragma mark - UI布局
- (void)setupLayout {
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self).insets(UIEdgeInsetsMake(0, 0, 0, 0));
    }];
    
    [self.levelLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(5);
        make.left.offset(15);
    }];
    
    [self.valueLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.levelLb.mas_bottom).offset(13);
        make.left.offset(15);
    }];
    
    [self.loveImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.levelLb);
        make.right.offset(-15);
    }];
    
    [self.littleLevelLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(self.loveImgView).multipliedBy(0.8);
        make.bottom.equalTo(self.loveImgView.mas_bottom).offset(-3);
        make.centerX.equalTo(self.loveImgView);
        make.height.mas_equalTo(10);
    }];
    
    [self.helpBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.valueLb);
        make.centerX.equalTo(self.loveImgView);
    }];
    
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.valueLb.mas_bottom).offset(10);
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(5);
    }];
}

// 加载数据
- (void)attachData:(QX9_GCIntimacyModel_MY7 *)data {
    self.levelLb.text = [[NSString alloc] initWithFormat:@"亲密度Lv.%ld",data.intimacyLevel];
    NSString *value1 = [[NSString alloc] initWithFormat:@"当前亲密度为%.f",floorf(data.intimacyValue/100.0)];
    NSString *value2 = [[NSString alloc] initWithFormat:@"（距下一等级差%.f）",ceilf(data.nextLevelValue/100.0)];
    NSString *str = [[NSString alloc] initWithFormat:@"%@%@",value1,value2];
    NSMutableAttributedString *valueAtt = [[NSMutableAttributedString alloc]initWithString:str];
    NSRange range1 = [str rangeOfString:value1];
    NSRange range2 = [str rangeOfString:value2];
    [valueAtt addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"68244A"] range:range1];
    [valueAtt addAttribute:NSForegroundColorAttributeName value:[UIColor colorWithHexString:@"DE76B1"] range:range2];
    self.valueLb.attributedText = valueAtt;
    self.littleLevelLb.text = [[NSString alloc] initWithFormat:@"Lv.%ld",data.intimacyLevel];
    CGFloat progress = (data.intimacyValue - data.levelStartValue)/(data.intimacyValue - data.levelStartValue + data.nextLevelValue);
    self.progressView.progress = progress >= 0.0 ? progress : 0.0;
}

#pragma mark - lazy
- (UIView *)containerView {
    if (!_containerView) {
        _containerView = [[UIView alloc]init];
    }
    return _containerView;
}

- (UILabel *)levelLb {
    if (!_levelLb) {
        _levelLb = [[UILabel.new makeTextColor:[UIColor colorWithHexString:@"68244A"]] makeFont:GCFont_Medium(20)];
    }
    return _levelLb;
}

- (UILabel *)valueLb {
    if (!_valueLb) {
        _valueLb = [[UILabel.new makeTextColor:[UIColor colorWithHexString:@"68244A"]] makeFont:GCFont_Medium(13)];
    }
    return _valueLb;
}

- (UIImageView *)loveImgView {
    if (!_loveImgView) {
        _loveImgView = [[UIImageView alloc]initWithImage:[GCIMModuleService imageNamed:@"intimacy_icon"]];
    }
    return _loveImgView;
}

- (UILabel *)littleLevelLb {
    if (!_littleLevelLb) {
        _littleLevelLb = [[[[UILabel.new makeTextColor:[UIColor colorWithHexString:@"FFFFFF"]] makeFont:GCFont_Medium(8)]  makeBackgroundColor:[UIColor colorWithHexString:@"68244A"]] makeAlignment:NSTextAlignmentCenter];
        GCViewRadius(_littleLevelLb, 5);
    }
    return _littleLevelLb;
}

- (UIButton *)helpBtn {
    if (!_helpBtn) {
        _helpBtn = [[UIButton buttonWithType:(UIButtonTypeCustom)] makeImage:[GCIMModuleService imageNamed:@"intimacy_help"]];
    }
    return _helpBtn;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] init];
        _progressView.progressTintColor = [UIColor colorWithHexString:@"FF5F9F"];
        _progressView.trackTintColor    = [UIColor whiteColor];
    }
    return _progressView;
}

- (void)dealloc {
    NSLog(@"♻️♻️ %@",NSStringFromClass([self class]));
}


@end
