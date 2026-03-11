//
//  GCEditInfoHeaderView.m
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import "QX9_GCEditInfoHeaderView_MY7.h"
#import "GCPublic.h"
#import "UIView+Gradient.h"
#import "AttributedStringCommon.h"

@interface QX9_GCEditInfoHeaderView_MY7 ()

//@property (nonatomic, strong)UIView *cornerView;

/** bigPicImg */
@property (nonatomic, strong) UIImageView *bigPicImg;


@property (nonatomic, weak) UILabel *smallTitleLb;
@property (nonatomic, weak) UIView *lastView;

@end

@implementation QX9_GCEditInfoHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
       // self.backgroundColor = [UIColor clearColor];
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    
    UIColor *color1 = Color(@"#FFD5EB");
    UIColor *color2 = Color(@"#FFFFFF");
    
    [self setupGradientViewUpDownWithColors:@[KMainColor,KMainColor]];
    
    UIView *container = self;
    
    UILabel *titleLb = UILabel.new;
    titleLb.font = Fnt(20);
    titleLb.text = @"请上传本人高清正面靓照";
    titleLb.textColor = Color(@"#333333");
    [container addSubview:titleLb];
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.offset(16);
        
    }];
    
    UILabel *desLabel = UILabel.new;
    desLabel.text = @"五官清晰的照片，会更受欢迎哦~";
    desLabel.textColor = Color(@"#666666");
    desLabel.font = Fnt(10);
    [container addSubview:desLabel];
    [desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLb.mas_bottom).offset(8);
        make.left.offset(16);
    }];
    
    UILabel *bigTitleLb = UILabel.new;
    [container addSubview:bigTitleLb];
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:@"正确示范" font:Fnt(14) textColor:Color(@"#03081B") scale:NO];
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:@"（清晰居中正脸照）" font:Fnt(14) textColor:Color(@"#FF1212") scale:NO];
    [as1 appendAttributedString:as2];
    bigTitleLb.attributedText = as1;
    
    [bigTitleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(desLabel.mas_bottom).offset(10);
        make.left.offset(16);
    }];
    
    
    CGFloat bigImgW = Screen_W- 2*10;
    float rate = 0.64;
    CGFloat bigImgH = rate*bigImgW;
    [container addSubview:self.bigPicImg];
    [self.bigPicImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bigTitleLb.mas_bottom).offset(10);
        make.centerX.offset(0);
        make.width.equalTo(@(bigImgW));
        make.height.mas_equalTo(bigImgH-30);
    }];
    
    UILabel *exampleLb = UILabel.new;
    exampleLb.font = Fnt(14);
    exampleLb.textAlignment = NSTextAlignmentCenter;
    exampleLb.backgroundColor = Color(@"#434343,0.3");
    exampleLb.text = @"示例";
    exampleLb.frame = CGRectMake(0, 0, 60, 25);
    exampleLb.textColor = UIColor.whiteColor;
    [self.bigPicImg addSubview:exampleLb];
    [exampleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(0);
        make.left.offset(0);
        make.width.equalTo(@(60));
        make.height.equalTo(@(25));
    }];
    [exampleLb roundCornerRadius:@[@0,@16,@6,@0]];

    UILabel *smallTitleLb = UILabel.new;
    smallTitleLb.font = Fnt(14);
    smallTitleLb.textColor = Color(@"#03081B");
    smallTitleLb.text = @"错误示范";
    [container addSubview:smallTitleLb];
    [smallTitleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.equalTo(self.bigPicImg.mas_bottom).offset(10);
    }];
    
    self.smallTitleLb = smallTitleLb;
    
    [self createThreeUI];
    
    
    UIButton *knowBtn = UIButton.new;
    
    UIColor *btnColor1 = Color(@"#FF4868");
    UIColor *btnColor2 = Color(@"#FE53B0");
    knowBtn.titleLabel.font = Fnt(14);
    [knowBtn setupGradientViewUpDownWithColors:@[btnColor1,btnColor2]];
    [knowBtn addTarget:self action:@selector(bottomActions:) forControlEvents:UIControlEventTouchUpInside];
    [knowBtn setTitle:@"知道了，去上传" forState:UIControlStateNormal];
    
    GCViewRadius(knowBtn, 20);
    
    [self addSubview:knowBtn];
    
    [knowBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.lastView.mas_bottom).offset(24);
        make.height.equalTo(@(40));
        make.left.offset(44);
        make.right.offset(-44);
        make.bottom.offset(-SafeArea_H-12);
    }];
    
    
    [self layoutIfNeeded];
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    
    self.frame = CGRectMake(0, 0, Screen_W, height);
    
    [self roundCornerRadius:@[@0,@10,@0,@10]];
    
    
}



#pragma mark - action

- (void)bottomActions:(UIButton *)button
{
    !_bottomHandler ?: _bottomHandler();
}

#pragma mark -- lazy




/** bigPicImg */
-(UIImageView *)bigPicImg{
    if (!_bigPicImg) {
        _bigPicImg = [UIImageView new];
        _bigPicImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_bigPicImg, 6);
        _bigPicImg.image = [UIImage imageNamed:@"mine_editinfo_header_temp"];
        
    }
    return _bigPicImg;
}



// 创建三个错误样式的图
-(void)createThreeUI{
    
    UIView *container = self;
    
    NSArray *labTextArr = @[@"不露正脸",@"模糊不清",@"涉黄引诱"];
    
    
    CGFloat imgOffsetX = 15;
    CGFloat imgSpaceX = 20;
    
    CGFloat imgH = (Screen_W - imgOffsetX*2 - (labTextArr.count - 1)*imgSpaceX)/3.0f;
    
    
    
    for (int i = 0; i < labTextArr.count; i ++) {
        // 图片
       // CGFloat spaceW = (Screen_W - (26 * 2 + 120 + 56 * 3))/3.0;
        UIImageView *img = [[UIImageView alloc] initWithFrame:CGRectZero];
        GCViewRadius(img, 6);
        img.contentMode = UIViewContentModeScaleAspectFill;
       // img.image = [UIImage imageNamed:[NSString stringWithFormat:@"mine_editinfo_%d",i]];
        img.image = [UIImage imageNamed:[NSString stringWithFormat:@"mine_editinfo_%d",i]];
        [container addSubview:img];
        CGFloat rightX = imgOffsetX + (imgH + imgSpaceX)*i;
        [img mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.smallTitleLb.mas_bottom).offset(4);
            make.left.offset(rightX);
            make.width.height.equalTo(@(imgH-20));
        }];
        
        // lab
        UILabel *lab = [[UILabel alloc] initWithFrame:CGRectZero];
        lab.textAlignment = 1;
        lab.text = labTextArr[i];
        lab.textColor = Color(@"#7B7B7B");
        lab.font = Fnt(12);
        [container addSubview:lab];
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(img.mas_centerX);
            make.top.equalTo(img.mas_bottom).offset(2);
            make.height.mas_equalTo(14);
        }];
        
        // icon
        CGFloat imgTempX = img.frame.origin.x;
        UIImageView *icon = [[UIImageView alloc] initWithFrame:CGRectZero];
        GCViewRadius(img, 6);
        icon.contentMode = UIViewContentModeScaleAspectFill;
        icon.image = [UIImage imageNamed:@"mine_editinfo_false"];
        [container addSubview:icon];
        
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(img.mas_right);
            make.centerY.equalTo(img.mas_top);
        }];
        
        self.lastView = lab;
        
    }
    UIButton *privaBtn = [[UIButton alloc]init];
    [self addSubview:privaBtn];
    [privaBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.top.equalTo(self.lastView.mas_bottom).offset(2);
        make.height.mas_equalTo(14);
        make.width.mas_equalTo(200);
    }];
    [privaBtn setTitle:@"《隐私条款》" forState:0];
    [privaBtn setTitleColor:[UIColor redColor] forState:0];
    privaBtn.titleLabel.font = [UIFont systemFontOfSize:12];
    [privaBtn addTarget:self action:@selector(privaAct) forControlEvents:UIControlEventTouchUpInside];
    
}

- (void)privaAct{
    if(self.privaHandler){
        self.privaHandler();
    }  
}


+ (void)showAlertWithHandler:(void (^)(void))handler
{
    QX9_GCEditInfoHeaderView_MY7 * alertV = [[QX9_GCEditInfoHeaderView_MY7 alloc] init];
    alertV.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:YES];
       
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    // 关闭
    WeakSelf(alert);
    [alertV setBottomHandler:^{
        !handler ?: handler();
        [alert hide];
    }];
    [alertV setPrivaHandler:^{
        [alert hide];
    }];
    
}

@end
