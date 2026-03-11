//
//  QX9_GCIntimacyToastView_MY7.m
//  GCIM
//
//  Created by Apple on 2023/12/4.
//

#import "QX9_GCIntimacyToastView_MY7.h"
#import "GCPublic.h"

@interface QX9_GCIntimacyToastView_MY7 ()

@property (nonatomic, strong)UILabel *textLb;
@property (nonatomic, strong)UIImageView *iconImgV;
//@property (nonatomic ,strong)NSString *content;

@end

@implementation QX9_GCIntimacyToastView_MY7


- (instancetype)initWithMsg:(NSString *)msg
{
    self = [super init];
    if(self){
        //_content = msg;
        [self addSubview:self.textLb];
        [self addSubview:self.iconImgV];
        self.textLb.text = msg ?: @"";
        self.backgroundColor = [UIColor colorWithHexString:@"#FF1980"];
        GCViewRadius(self, 6.0f);
        [self setUpUI];
    }
    return self;
}


- (void)setUpUI
{
    
    CGSize lbSize = [self.textLb.text boundingRectWithSize:(CGSizeMake(UIScreen.mainScreen.bounds.size.width * 0.6, UIScreen.mainScreen.bounds.size.height*0.8)) options:(NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading) attributes:@{NSFontAttributeName : GCFont_Medium(10)} context:nil].size;
    
    CGFloat paddingT = 8;
    CGFloat lbWidth = lbSize.width + 1;
    CGFloat lbHeight = lbSize.height + 1;
    CGFloat containH = lbHeight + paddingT*2;
    CGFloat iconW = 18;
    CGFloat iconH = 13;
    CGFloat containW = paddingT + iconW + 5+lbWidth + paddingT;
    
    self.frame = CGRectMake(0, 0, containW, containH);
    
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.mas_left).offset(paddingT);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(iconW));
        make.height.equalTo(@(iconH));
    }];
    
    [self.textLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconImgV.mas_right).offset(5);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containW));
        make.height.equalTo(@(containH));
    }];
    
    __weak typeof(self) weakSelf = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakSelf hidden];
    });
    
}


- (void)hidden
{
    [UIView animateWithDuration:0.25 animations:^{
        self.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

+ (UIWindow *)topWindow {
    UIWindow *window = [[UIApplication sharedApplication].delegate window];
    if (!window) {
        window = [[[UIApplication sharedApplication] windows] lastObject];
    }
    if (window.windowLevel != UIWindowLevelNormal) {
        NSArray *windows = [[UIApplication sharedApplication] windows];
        for(UIWindow * tmpWin in windows) {
            if (tmpWin.windowLevel == UIWindowLevelNormal) {
                window = tmpWin;
                break;
            }
        }
    }
    return window;
}


+ (void)showMsg:(NSString *)msg
{
    QX9_GCIntimacyToastView_MY7 *view = [[QX9_GCIntimacyToastView_MY7 alloc] initWithMsg:msg];
    UIView *superView = [QX9_GCIntimacyToastView_MY7 topWindow];
    [superView addSubview:view];
    CGFloat width = view.size.width;
    CGFloat height = view.size.height;
    view.frame = CGRectMake((Screen_W-width)/2.0f, NaviBar_H+10,width , height);
}

#pragma mark - 懒加载

- (UILabel *)textLb
{
    if(!_textLb){
        _textLb = UILabel.new;
        _textLb.textColor = UIColor.whiteColor;
        _textLb.numberOfLines = 0;
        _textLb.font = GCFont_Medium(10);
    }
    return _textLb;
}

- (UIImageView *)iconImgV
{
    if(!_iconImgV){
        _iconImgV = UIImageView.new;
        _iconImgV.image = [GCIMModuleService imageNamed:@"toast_icon"];
    }
    return _iconImgV;
}

@end
