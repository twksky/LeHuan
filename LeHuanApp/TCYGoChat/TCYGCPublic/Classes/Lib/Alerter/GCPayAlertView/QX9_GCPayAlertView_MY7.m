//
//  QX9_GCPayAlertView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/12/20.
//

#import "QX9_GCPayAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>

@interface QX9_GCPayAlertView_MY7 ()

@property (nonatomic, strong)UIView *containerV;

// 当前支付方式 0，没有选择 1：微信 2: 支付宝
@property (nonatomic, assign) NSInteger  currentPayIndex;

@property (nonatomic ,strong) NSMutableArray *payBtns;

@property (nonatomic, copy)PayResultHandler payHandler;
@property (nonatomic, copy)void(^dismissHandler)(void);

@end

@implementation QX9_GCPayAlertView_MY7


- (instancetype)initWithPayHandler:(PayResultHandler)payHandler
{
    self = [super init];
    if(self){
        _currentPayIndex = 0;
        _payHandler = payHandler;
        [self setupView];
    }
    return self;
}




- (void)setupView
{
    self.backgroundColor = [UIColor clearColor];
    [self addSubview:self.containerV];
    
    
    [self.containerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    UIButton *closeBtn = UIButton.new;
    [closeBtn setImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
    [closeBtn addTarget:self action:@selector(closeAction) forControlEvents:UIControlEventTouchUpInside];
    [self.containerV addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(15);
        make.right.offset(-15);
        make.width.height.equalTo(@(30));
    }];
    
    
    UILabel *titleLb = UILabel.new;
    titleLb.text = @"支付方式";
    titleLb.font = GCFont(12);
    titleLb.textColor = GCColor_Text4;
    [self.containerV addSubview:titleLb];
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(closeBtn.mas_centerY);
        make.left.offset(12);
        make.height.equalTo(@(20));
    }];
    
    
    NSArray *titles = @[@"微信",@"支付宝"];
    NSArray *images = @[@"icon_wechat",@"icon_alipay"];
    CGFloat itemsH = 40;
    UIView *lastView = nil;
    
    for (NSInteger i = 0; i<titles.count; i++) {
        //UIView *aView = UIView.new;
        UIView *aView = [self singlePayView:titles[i] imgName:images[i]];
        aView.tag = 100 + i;
        [self.containerV addSubview:aView];
        [aView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(titleLb.mas_bottom).offset(itemsH*i + 20);
            make.left.offset(0);
            make.right.offset(0);
            make.height.equalTo(@(itemsH));
        }];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(paySelect:)];
        [aView addGestureRecognizer:tap];
        UIButton *gouBtn = (UIButton *)[aView viewWithTag:103];
        if(gouBtn){
            [self.payBtns addObject:gouBtn];
        }
        lastView = aView;
    }
    
    if(self.payBtns.count >0){
        self.currentPayIndex = 1;
    }
    
    [self configCurrentPayWithIndex:0];
    
    UIButton *payBtn = UIButton.new;
    payBtn.backgroundColor = GCColor_Main;
    payBtn.layer.cornerRadius = 6.0f;
    [payBtn setTitle:@"立即支付" forState:UIControlStateNormal];
    payBtn.titleLabel.font = GCFont(16);
    [payBtn addTarget:self action:@selector(payActions:) forControlEvents:UIControlEventTouchUpInside];
    
    [self.containerV addSubview:payBtn];
    [payBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(lastView.mas_bottom).offset(itemsH);
        make.left.offset(20);
        make.right.offset(-20);
        make.height.equalTo(@(45));
        make.bottom.offset(-BottomBar_H-20);
    }];
   
    CGFloat height = [self systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = self.frame;
    frame.size.height = height;
    frame.size.width = width;
    self.frame = frame;
    
    self.containerV.frame = self.bounds;
    [self.containerV roundCornerRadius:@[@16,@0,@0,@16]];
    
}

#pragma mark - getter



- (UIView *)singlePayView:(NSString *)title imgName:(NSString *)imgName
{
    UIView *aView = UIView.new;
    UIImageView *icon = UIImageView.new;
    icon.image = [GCMineModuleService imageNamed:imgName];
    [aView addSubview:icon];
    
    UILabel *titleLb = UILabel.new;
    titleLb.font = GCFont(14);
    titleLb.textColor = GCColor_Text1;
    titleLb.text = title;
    
    [aView addSubview:titleLb];
    
    UIButton *gouBtn = UIButton.new;
    [gouBtn setImage:[GCModuleService imageNamed:@"newer_gou"] forState:UIControlStateSelected];
    [gouBtn setImage:[GCModuleService imageNamed:@"newer_quan"] forState:UIControlStateNormal];
    [aView addSubview:gouBtn];
    
    [icon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(aView.mas_centerY);
        make.left.offset(12);
        make.width.height.equalTo(@(25));
    }];
    
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(aView.mas_centerY);
        make.left.equalTo(icon.mas_right).offset(12);
        make.height.equalTo(@(25));
    }];
    
    [gouBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(aView.mas_centerY);
        make.right.offset(-15);
        make.width.height.equalTo(@(20));
    }];
    gouBtn.tag = 103;
    return aView;
}


#pragma mark - actions

- (void)hiddenAlert
{
    !_dismissHandler ?: _dismissHandler();
}

- (void)closeAction
{
    [self hiddenAlert];
}

- (void)paySelect:(UITapGestureRecognizer *)tap
{
    NSInteger index = tap.view.tag - 100;
    
    [self configCurrentPayWithIndex:index];
    
}

- (void)payActions:(UIButton *)btn
{
    if(self.currentPayIndex <= 0){
        MWToast.show(@"请选择支付方式");
        return;
    }
    !_payHandler ?: _payHandler(self.currentPayIndex);
    
    [self hiddenAlert];
}

- (void)configCurrentPayWithIndex:(NSInteger)index
{
    if(self.payBtns.count <= 0) return;
    if(self.currentPayIndex <= 0) return;
    
    for (UIButton *btn in self.payBtns) {
        //btn.backgroundColor = [UIColor colorWithHexString:@"#F5F6FA"];
        btn.selected = NO;
    }
    
    UIButton *selectBtn = self.payBtns[index];
    selectBtn.selected = YES;
    self.currentPayIndex = index +1;
    
}



#pragma mark - getter

- (UIView *)containerV
{
    if(!_containerV){
        _containerV = UIView.new;
        _containerV.backgroundColor = [UIColor whiteColor];
        
    }
    return _containerV;
}

- (NSMutableArray *)payBtns
{
    if(!_payBtns){
        _payBtns = [NSMutableArray array];
    }
    return _payBtns;
}

#pragma mark - showView

+ (void)showPayView:(PayResultHandler)payHandler
{
    QX9_GCPayAlertView_MY7 * alertV = [[QX9_GCPayAlertView_MY7 alloc] initWithPayHandler:payHandler];
    alertV.y = Screen_H;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:NO];
   
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    
    // 关闭
    WeakSelf(alert);
    [alertV setDismissHandler:^{
        StrongSelf(alert);
        [alert hide];
    }];
}

@end
