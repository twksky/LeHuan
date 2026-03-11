//
//  GCLoginThirdLoginView.m
//  GCLogin
//
//  Created by pst on 2022/1/18.
//

#import "QX9_GCLoginThirdLoginView_MY7.h"
#import <GCPublic/GCModuleService.h>
#import <GCPublic/GCPublic.h>
#import <MWThirdShare/MWShareService.h>

@implementation TCYGCLoginThirdLoginBtnModel

@end

@interface QX9_GCLoginThirdLoginView_MY7 ()

/*
 * UI适配规则：顺序：微信、QQ、苹果，如果没有安装，则隐藏，苹果登录需在iOS13系统以上；
 */
/* btnBgView */
@property(nonatomic,strong)UIView *btnBgView;

/* 按钮数组 */
@property(nonatomic,strong)NSMutableArray *btnMoldels;
@end

@implementation QX9_GCLoginThirdLoginView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    
    [self btnBgView];
    
    // 是否安装微信
    if ([MWShareService isWXAppInstalled]) {
        GCLoginThirdLoginBtnModel *model = [GCLoginThirdLoginBtnModel new];
        model.type = GCLoginThirdLoginViewTypeWechat;
        model.imageString = @"login_wechat_icon";
        [self.btnMoldels addObject:model];
    }
    // 是否安装QQ
    if ([MWShareService isQQInstalled]) {
        GCLoginThirdLoginBtnModel *model = [GCLoginThirdLoginBtnModel new];
        model.type = GCLoginThirdLoginViewTypeQQ;
        model.imageString = @"login_qq_icon";
        [self.btnMoldels addObject:model];
    }
    // 是否需要苹果登录
    if (@available(iOS 13.0, *)) {
        // 如果没有其他第三方登录，apple登录也不显示
        if (self.btnMoldels.count > 0) {
            /*
            GCLoginThirdLoginBtnModel *model = [GCLoginThirdLoginBtnModel new];
            model.type = GCLoginThirdLoginViewTypeApple;
            model.imageString = @"login_apple_icon";
            [self.btnMoldels addObject:model];*/
            
        }
        
    }
    
    UIButton *preBtn = nil;
    for (int i = 0; i < self.btnMoldels.count; i ++ ) {
        GCLoginThirdLoginBtnModel *model = self.btnMoldels[i];
        UIButton *btn = [UIButton new];
        [btn setImage:[GCLoginModuleService imageNamed:model.imageString] forState:UIControlStateNormal];
        [btn addTarget:self action:@selector(thirdLoginClicked:) forControlEvents:UIControlEventTouchUpInside];
        btn.tag = i;
        [self.btnBgView addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(60);
            make.top.equalTo(self);
            if (preBtn) {
                make.left.equalTo(preBtn.mas_right).mas_offset(12);
                if (i == self.btnMoldels.count - 1) {
                    make.right.equalTo(self.btnBgView.mas_right);
                }
            }
            else{
                if (self.btnMoldels.count == 1) {
                    make.centerX.equalTo(self.btnBgView);
                    make.left.right.equalTo(self.btnBgView);
                }
                else{
                    make.left.equalTo(self.btnBgView.mas_left);
                }
                
            }
        }];
        preBtn = btn;
    }
}

#pragma mark -- lazy

- (NSMutableArray *)btnMoldels{
    if (!_btnMoldels) {
        _btnMoldels = [NSMutableArray new];
    }
    return _btnMoldels;
}

-(UIView *)btnBgView{
    if (!_btnBgView) {
        _btnBgView = [UIView new];
//        _btnBgView.backgroundColor = [UIColor redColor];
        [self addSubview:_btnBgView];
        [_btnBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.centerX.equalTo(self);
        }];
    }
    return _btnBgView;
}

#pragma mark -- action

// 第三方登录
-(void)thirdLoginClicked:(UIButton *)button{
    GCLoginThirdLoginBtnModel *model = self.btnMoldels[button.tag];
    !self.didLoginThirdLoginViewActionHandle ?: self.didLoginThirdLoginViewActionHandle(model.type);
}

@end
