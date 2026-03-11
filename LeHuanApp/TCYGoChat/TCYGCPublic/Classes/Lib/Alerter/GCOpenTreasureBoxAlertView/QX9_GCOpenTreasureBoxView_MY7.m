//
//  QX9_GCOpenTreasureBoxView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/7/13.
//

#import "QX9_GCOpenTreasureBoxView_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCOpenTreasureBoxView_MY7 ()

@property (nonatomic, strong)UIView *container;
@property (nonatomic, strong)UILabel *titleLb;
@property (nonatomic, strong)UIImageView *boxImgView;

@property (nonatomic, strong)UIButton *cancelBtn;
@property (nonatomic, strong)UIButton *enterBtn;


@end

@implementation QX9_GCOpenTreasureBoxView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        self.frame = [UIScreen mainScreen].bounds;
        self.backgroundColor = [UIColor clearColor];
        [self setUpUI];
        
    }
    return self;
}

- (void)setUpUI
{
    CGFloat containerX = 40;
    
    CGFloat containerW = Screen_W-2*containerX;
    [self addSubview:self.container];
    [self.container addSubview:self.titleLb];
    [self.container addSubview:self.boxImgView];
    [self.container addSubview:self.cancelBtn];
    [self.container addSubview:self.enterBtn];
    
    
//    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerX.equalTo(self.mas_centerX);
//        make.centerY.equalTo(self.mas_centerY);
//        make.width.equalTo(@(containerW));
//        make.height.equalTo(@(200));
//    }];
    
    CGFloat titleH = 50;
    
    [self.titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(titleH));
    }];
    
    CGFloat imgY = 20;
    CGFloat boxH = 80;
    
    [self.boxImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLb.mas_bottom).offset(imgY);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.height.equalTo(@(boxH));
    }];
    
    CGFloat btnH = 44;
    
    
    
    self.cancelBtn.layer.cornerRadius = 6.0f;
    self.enterBtn.layer.cornerRadius = 6.0f;
    
    CGFloat btnY = 25;
    
    CGFloat btnW = (containerW - 30*3)/2.0f;
    //CGFloat btnW = 110;
    [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.boxImgView.mas_bottom).offset(25);
        make.right.equalTo(self.container.mas_centerX).offset(-15);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.cancelBtn.mas_centerY);
        make.left.equalTo(self.container.mas_centerX).offset(15);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    CGFloat containerH = titleH + imgY + boxH + btnY + btnH + 20;
    
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.mas_centerX);
        make.centerY.equalTo(self.mas_centerY);
        make.width.equalTo(@(containerW));
        make.height.equalTo(@(containerH));
    }];

}


- (void)updateData:(NSString *)iconUrl
{
    [self.boxImgView sd_setImageWithURL:[NSURL URLWithString:iconUrl] placeholderImage:nil completed:nil];
}

#pragma mark - actions

- (void)enterActions
{
    if(self.bottomHandler) self.bottomHandler(1);
}

- (void)cancelActions
{
    if(self.bottomHandler) self.bottomHandler(0);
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
        _titleLb.text = @"是否打开宝箱?";
    }
    return _titleLb;
}

- (UIImageView *)boxImgView
{
    if(!_boxImgView){
        _boxImgView = UIImageView.new;
        _boxImgView.contentMode = UIViewContentModeScaleAspectFill;
        _boxImgView.userInteractionEnabled = YES;
    }
    return _boxImgView;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        _enterBtn.backgroundColor = GCColor_Main;
        [_enterBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _enterBtn.titleLabel.font = GCFont_Regular(16);
        [_enterBtn addTarget:self action:@selector(enterActions) forControlEvents:UIControlEventTouchUpInside];
        [_enterBtn setTitle:@"打开" forState:UIControlStateNormal];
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
        [_cancelBtn addTarget:self action:@selector(cancelActions) forControlEvents:UIControlEventTouchUpInside];
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    }
    return _cancelBtn;
}

@end
