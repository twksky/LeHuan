//
//  GCMomentInteractView.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentInteractView_MY7.h"
#import "GCMomentModuleService.h"
#import "GCPublic.h"

@interface QX9_GCMomentInteractView_MY7 ()
//icon
@property (nonatomic, strong) UIImageView *iconView;
//数字
@property (nonatomic, strong) UILabel *countLabel;
@end

@implementation QX9_GCMomentInteractView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.iconView];
       // self.backgroundColor = UIColor.redColor;
        [self addSubview:self.countLabel];
        
        /*
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(2);
           // make.centerY.offset(0);
            make.left.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(18, 18));
        }];
        [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.left.mas_equalTo(22);
            make.top.mas_equalTo(0);
           // make.bottom.mas_equalTo(0);
           // make.centerY.offset(0);
            make.height.mas_equalTo(22);
            make.right.mas_equalTo(0);
           // make.width.mas_greaterThanOrEqualTo(26);
            make.bottom.mas_equalTo(0);
        }];*/
        
        
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(2);
            make.left.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(18, 18));
        }];
        [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(22);
            make.top.mas_equalTo(0);
            make.bottom.mas_equalTo(0);
            make.height.mas_equalTo(22);
            make.right.mas_equalTo(0);
            make.width.mas_greaterThanOrEqualTo(26);
        }];
        
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 通过viewModel刷新
- (void)reloadWithViewModel:(GCMomentInteracViewModel *)viewModel {
    _viewModel = viewModel;
    self.iconView.image = [UIImage imageNamed:viewModel.imageName];
    
    NSString *text = @"";
    if (viewModel.type == GCMomentInteractTypeForward) {
        text = @"分享";
    }else if (viewModel.type == GCMomentInteractTypeComment){
        text = @"评论";
    }else if(viewModel.type == GCMomentInteractTypePraise){
        text = @"点赞";
    }
    
    if (viewModel.countStr.length >0) {
        self.countLabel.text = viewModel.countStr;
    }else{
        self.countLabel.text = text;
    }
    if (viewModel.isHighlight) {
        self.countLabel.textColor = Color(viewModel.highlightTextColor);
    }else{
        self.countLabel.textColor = Color(viewModel.normalTextColor);
    }
}

/// 点击事件
- (void)tapAction {
    !self.viewModel.clickHandler ?: self.viewModel.clickHandler();
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [UIImage imageNamed:@"moment_icon_publish"];
    }
    return _iconView;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = Fnt(12);
        _countLabel.textColor = GCColor_Text4;
        _countLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _countLabel;
}

@end
