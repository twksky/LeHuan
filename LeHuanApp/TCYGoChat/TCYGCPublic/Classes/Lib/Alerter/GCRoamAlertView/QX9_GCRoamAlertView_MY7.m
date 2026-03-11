//
//  GCRoamAlertView.m
//  AFBrowser
//
//  Created by Apple on 2023/4/24.
//

#import "QX9_GCRoamAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "AttributedStringCommon.h"

@interface QX9_GCRoamAlertView_MY7 ()

@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UILabel *contentLb1;
@property (nonatomic, strong)UILabel *contentLb2;
@property (nonatomic, strong)UILabel *contentLb3;


@property (nonatomic,strong)UIButton *protocolBtn;
@property (nonatomic,strong)UILabel* protocolLab;

@property (nonatomic, strong) UIButton *enterBtn;
@property (nonatomic, strong) UIButton *cancelBtn;





@end

@implementation QX9_GCRoamAlertView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    self.frame = [UIScreen mainScreen].bounds;
    [self addSubview:self.container];
    [self.container addSubview:self.titleLb];
    [self.container addSubview:self.contentLb1];
    [self.container addSubview:self.contentLb2];
    [self.container addSubview:self.contentLb3];
    [self.container addSubview:self.protocolBtn];
    [self.container addSubview:self.protocolLab];
    
    [self.container addSubview:self.cancelBtn];
    [self.container addSubview:self.enterBtn];
    
    
    CGFloat containerX = 60;
    CGFloat containerW = Screen_W-2*containerX;
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
       // make.height.equalTo(@(300));
    }];
    
    CGFloat contentTxtY = 10;
    
    CGFloat txtX  = 16;
    CGFloat contentTxtW = containerW -2*txtX;
    
    CGFloat titleH = 40;
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo()
        make.top.equalTo(self.container.mas_top).offset(contentTxtY);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(contentTxtW));
        make.height.equalTo(@(titleH));
    }];
    
   // self.contentLb1.frame = CGRectMake(0, 0, contentTxtW, 0);
   // [self.contentLb1 sizeToFit];
    
    [self setContent1Text:10];
    CGSize content1Size = [AttributedStringCommon sizeWithText:self.contentLb1.text font:self.contentLb1.font maxSize:CGSizeMake(contentTxtW, CGFLOAT_MAX)];
    
    [self.contentLb1 mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo()
        make.top.equalTo(self.titleLb.mas_bottom).offset(0);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(contentTxtW));
        make.height.equalTo(@(content1Size.height+10));
    }];
    
    CGFloat contentLb1Y = 0;
    
    
    [self setContent2Text:0 leftCount:0];
    CGSize content2Size = [AttributedStringCommon sizeWithText:self.contentLb2.text font:self.contentLb2.font maxSize:CGSizeMake(contentTxtW, CGFLOAT_MAX)];
    

    [self.contentLb2 mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo()
        make.top.equalTo(self.contentLb1.mas_bottom).offset(contentLb1Y);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(contentTxtW));
        make.height.equalTo(@(content2Size.height+10));
    }];
    
    CGSize content3Size = [AttributedStringCommon sizeWithText:self.contentLb3.text font:self.contentLb3.font maxSize:CGSizeMake(contentTxtW, CGFLOAT_MAX)];
    
    CGFloat contentLb2Y = 0;


    [self.contentLb3 mas_makeConstraints:^(MASConstraintMaker *make) {
        //make.top.equalTo()
        make.top.equalTo(self.contentLb2.mas_bottom).offset(contentLb2Y);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.equalTo(@(contentTxtW));
        make.height.equalTo(@(content3Size.height+5));
    }];
    
    
    // 协议
    CGFloat protocolY = 15;
    [self.protocolBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentLb3.mas_bottom).offset(protocolY);
        make.left.equalTo(self.contentLb3.mas_left);
        make.height.width.equalTo(@(22));
    }];
    
    [self.protocolLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.protocolBtn.mas_centerY);
        make.left.equalTo(self.protocolBtn.mas_right);
        make.height.equalTo(@(22));
    }];
    
    
    // 底部btn
    CGFloat bottomBtnY = 20;
    CGFloat btnHeight = 44;
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.protocolLab.mas_bottom).offset(bottomBtnY);
        make.left.equalTo(self.container.mas_centerX).offset(25);
        make.height.equalTo(@(btnHeight));
        make.width.equalTo(@(88));
    }];
    
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.enterBtn.mas_centerY);
        make.right.equalTo(self.container.mas_centerX).offset(-25);
        make.height.equalTo(@(btnHeight));
        make.width.equalTo(@(88));
        make.bottom.equalTo(self.container.mas_bottom).offset(-30);
    }];
  
    [self setEnterBtnEnable:self.protocolBtn.selected];

}


- (void)setContent2Text:(NSInteger)useCount leftCount:(NSInteger)leftCount
{
    self.contentLb2.text = [NSString stringWithFormat:@"当日已使用次数%@次，历史免费剩余次数%@次",@(useCount),@(leftCount)];
}

- (void)setContent1Text:(NSInteger)jifen
{
    self.contentLb1.text = [NSString stringWithFormat:@"更换漫游位置，历史免费20次，每日更换次数不超过3次，当日次数超过3次，按每次10积分另外收费，收费次数不计入历史免费次数内，历史20次免费次数用完，超过次数按每次%@积分另外收费",@(jifen)];
    
    
   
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
        _titleLb.text = @"位置漫游";
    }
    return _titleLb;
}

- (UILabel *)contentLb1
{
    if(!_contentLb1){
        _contentLb1 = UILabel.new;
        _contentLb1.font = GCFont_Regular(14);
        _contentLb1.textColor = GCColor_Text4;
        _contentLb1.numberOfLines = 0;
    }
    return _contentLb1;
}

- (UILabel *)contentLb2
{
    if(!_contentLb2){
        _contentLb2 = UILabel.new;
        _contentLb2.font = GCFont_Regular(14);
        _contentLb2.textColor = [UIColor redColor];
       // _contentLb2.text = @"是否同意开启漫游功能,开启后可自定义所处位置";
        _contentLb2.numberOfLines = 0;
        
        //_contentLb2.text = [self setContent2Text:0 leftCount:0];
    }
    return _contentLb2;
}

- (UILabel *)contentLb3
{
    if(!_contentLb3){
        _contentLb3 = UILabel.new;
        _contentLb3.font = GCFont_Regular(14);
        _contentLb3.textColor = GCColor_Text4;
        _contentLb3.text = @"是否同意开启位置漫游功能,开启后可自定义所处的功能";
        _contentLb3.numberOfLines = 0;
        //_contentLb2.text = [self setContent2Text:0 leftCount:0];
    }
    return _contentLb3;
}


- (UIButton *)protocolBtn {
    if (!_protocolBtn) {
        _protocolBtn = [UIButton new];
        UIImage *iconNormalImage = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
        UIImage *iconSelectedImage = [GCModuleService imageNamed:@"icon_select_red_22"];
        [_protocolBtn mwui_setEnlargeEdgeWithLen:10];
        [_protocolBtn addTarget:self action:@selector(protocolClicked:) forControlEvents:UIControlEventTouchUpInside];
        [_protocolBtn setImage:iconNormalImage forState:UIControlStateNormal];
        [_protocolBtn setImage:iconSelectedImage forState:UIControlStateSelected];
        
    }
    return _protocolBtn;
}

-(UILabel *)protocolLab{
    if (!_protocolLab) {
        _protocolLab = [UILabel new];
        _protocolLab.textColor = GCColor_Text1;
        _protocolLab.font = GCFont_Regular(14);
        _protocolLab.text = @"我已阅读并同意上述积分收费标准";
    }
    return _protocolLab;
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
        [_enterBtn setTitle:@"同意" forState:UIControlStateNormal];
        
    }
    return _enterBtn;
}


- (UIButton *)cancelBtn
{
    if(!_cancelBtn){
        _cancelBtn = UIButton.new;
        _cancelBtn.backgroundColor = GCColor_Line;
        
        [_cancelBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _cancelBtn.titleLabel.font = GCFont_Regular(16);
        [_cancelBtn addTarget:self action:@selector(cancelActions:) forControlEvents:UIControlEventTouchUpInside];
        _cancelBtn.layer.cornerRadius = 5;
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    }
    return _cancelBtn;
}

- (void)setEnterBtnEnable:(BOOL)enable
{
    if(enable){
        self.enterBtn.userInteractionEnabled = YES;
        self.enterBtn.backgroundColor = GCColor_Main;
    }else{
        self.enterBtn.userInteractionEnabled = NO;
        self.enterBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
    }
}

#pragma mark - actions

- (void)uploadRoamView:(GCUserRoamModel *)roam
{
    [self setContent2Text:roam.dayCount leftCount:roam.sumCount];
    [self setContent1Text:roam.amount];
}


- (void)protocolClicked:(UIButton *)button
{
    button.selected = !button.selected;
    [self setEnterBtnEnable:self.protocolBtn.selected];
    
}

- (void)enterActions:(UIButton *)btn
{
    if(self.closeAction){
        self.closeAction(1);
    }
}

- (void)cancelActions:(UIButton *)btn
{
    if(self.closeAction){
        self.closeAction(0);
    }
}

@end
