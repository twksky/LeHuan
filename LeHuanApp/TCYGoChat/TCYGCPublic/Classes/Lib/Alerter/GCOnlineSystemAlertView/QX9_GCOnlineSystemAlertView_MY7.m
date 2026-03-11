//
//  GCOnlineSystemAlertView.m
//  AFBrowser
//
//  Created by Apple on 2023/4/12.
//

#import "QX9_GCOnlineSystemAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AFTimer.h"

@interface QX9_GCOnlineSystemAlertView_MY7 ()
@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UITextView *contentTxt;
@property (nonatomic, strong)UIButton *enterBtn;

@property (nonatomic, copy)NSString *title;
@property (nonatomic, copy)NSString *msg;

@property (nonatomic, assign)int32_t duration;

@property (nonatomic, strong)AFTimer *timer;

@property (nonatomic, assign)BOOL canClose;

@end

@implementation QX9_GCOnlineSystemAlertView_MY7



- (void)dealloc
{
    GCLog(@"GCOnlineSystemAlertView dealloc");
    if(_timer)  [_timer invalidate];
}

- (instancetype)initWithTitle:(NSString *)title
                   msg:(NSString *)msg
              duration:(int32_t)duration
{
   
    self = [super init];
    if (self) {
        _title = title;
       _msg = msg;
       _duration = duration;
        self.backgroundColor = [UIColor clearColor];
        [self setUpUI];

    }
    return self;
    
}

//- (instancetype)init {
//    if (self = [super init]) {
//        self.backgroundColor = [UIColor clearColor];
//        [self setUpUI];
//
//        //[self setupUIData];
//        //[self setupView];
//    }
//    return self;
//}

- (void)setUpUI
{
    self.frame = [UIScreen mainScreen].bounds;
    [self addSubview:self.container];
    [self.container addSubview:self.titleLb];
    [self.container addSubview:self.contentTxt];
    [self.container addSubview:self.enterBtn];
    
    CGFloat containerX = 60;
    
    CGFloat containerW = Screen_W-2*containerX;
    
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(300));
    }];
    
    CGFloat titleH = 50;
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(titleH));
    }];
    self.titleLb.text = _title;
    
    
    CGFloat txtX  = 10;
    CGFloat contentTxtW = containerW -2*txtX;
    
    CGFloat contentTxtY = 0;
    
    self.contentTxt.frame = CGRectMake(txtX, 40+contentTxtY, contentTxtW, 60);
    self.contentTxt.attributedText = [self contentAs];
    [self.contentTxt sizeToFit];
    
    CGFloat contentViewHeight = self.contentTxt.frame.size.height;
    if (contentViewHeight > UIScreen.mainScreen.bounds.size.height*0.5) {
        contentViewHeight = UIScreen.mainScreen.bounds.size.height*0.5;
    }
    
    if(contentViewHeight < 50){
        contentViewHeight = 50;
    }
    [self.contentTxt mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo()
        make.top.equalTo(self.titleLb.mas_bottom).offset(contentTxtY);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(contentTxtW));
        make.height.equalTo(@(contentViewHeight));
    }];
    
    CGFloat btnOffsetY = 20;
    CGFloat btnH = 44;
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentTxt.mas_bottom).offset(btnOffsetY);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(150));
        make.height.equalTo(@(btnH));
    }];
    
    CGFloat bottomY = 20;
    
    CGFloat containerH = titleH + contentTxtY + contentViewHeight + btnOffsetY + btnH +bottomY;
    
    [self.container mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(containerH));
    }];
    
    [self startTimer];
}


- (NSAttributedString *)contentAs{
    
    NSMutableParagraphStyle* paraStyle = [[NSMutableParagraphStyle alloc]init];
    paraStyle.alignment = NSTextAlignmentCenter;
    paraStyle.lineBreakMode = NSLineBreakByCharWrapping;
    //paraStyle.lineSpacing = 5;
    NSAttributedString* attributeStr = [[NSAttributedString alloc]initWithString:self.msg attributes:@{NSFontAttributeName : GCFont_Regular(14), NSForegroundColorAttributeName:GCColor_Text4,NSParagraphStyleAttributeName : paraStyle, NSKernAttributeName:@(1)}];
    
    return attributeStr;
}


- (void)startTimer
{
    if(!_timer && _duration >0){
        _timer = [AFTimer GCDTimerWithInterval:1.0 target:self selector:@selector(countDown) userInfo:nil repeats:YES queue:dispatch_get_global_queue( DISPATCH_QUEUE_PRIORITY_DEFAULT, 0)];
    }
    
    if(_timer == nil){
        [self.enterBtn setTitle:@"我知道了" forState:UIControlStateNormal];
       // self.canClose = YES;
        self.enterBtn.userInteractionEnabled = YES;
        self.enterBtn.backgroundColor = GCColor_Main;
        return;
    }
    
   
    //self.canClose = NO;
    self.enterBtn.backgroundColor =  GCColorFromStringA(@"F53A67", 0.3);
    self.enterBtn.userInteractionEnabled = NO;
    NSString *txt = [NSString stringWithFormat:@"%@s后可关闭",@(self.duration)];
    [self.enterBtn setTitle:txt forState:UIControlStateNormal];
    [_timer fire];
}

#pragma mark - actions
- (void)enterActions:(UIButton *)btn
{
    if(self.closeAction){
        self.closeAction();
    }
}

#pragma mark - getter
- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.layer.cornerRadius = 10;
        _container.backgroundColor = UIColor.whiteColor;
    }
    return _container;
}

- (UILabel *)titleLb
{
    if(!_titleLb){
        _titleLb = UILabel.new;
        _titleLb.textColor = GCColor_Text1;
        _titleLb.font = GCFont_Semibold(22);
        _titleLb.textAlignment = NSTextAlignmentCenter;
       
    }
    return _titleLb;
}

- (UITextView *)contentTxt
{
    if(!_contentTxt){
        _contentTxt = [[UITextView alloc]initWithFrame:CGRectZero];
        _contentTxt.scrollEnabled = YES;
        _contentTxt.editable = NO;
        _contentTxt.selectable = NO;
    }
    return _contentTxt;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions:) forControlEvents:UIControlEventTouchUpInside];
        _enterBtn.layer.cornerRadius = 5;
        
    }
    return _enterBtn;
}


#pragma mark - 倒计时处理


- (void)countDown
{
    
    MWSafePerformOnMainThead((^{
        self.duration--;
        
        if(self.duration <= 0){
            self.enterBtn.backgroundColor = GCColor_Main;
            self.enterBtn.userInteractionEnabled = YES;
            [self.enterBtn setTitle:@"我知道了" forState:UIControlStateNormal];
            [self.timer invalidate];
            
        }else{

            NSString *txt = [NSString stringWithFormat:@"%@s后可关闭",@(self.duration)];
            [self.enterBtn setTitle:txt forState:UIControlStateNormal];
        }
    }));
    
    
    
}

@end
