//
//  GCWriteOffBottomView.m
//  GCMine
//
//  Created by pst on 2022/6/1.
//

#import "QX9_GCWriteOffBottomView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCWriteOffBottomView_MY7()
/* 协议背景 */
@property(nonatomic,strong)UIView *protocolBgView;
/** 协议同意/不同意 */
@property (nonatomic, strong) UIButton *protocolBtn;
/* 我已确认同意 */
@property(nonatomic,strong)UILabel *protocolLab;
/* 注销 */
@property(nonatomic,strong)UIButton *writeOffBtn;
@end

@implementation QX9_GCWriteOffBottomView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - UI

-(void)configSubview{
    // 协议背景
    [self addSubview:self.protocolBgView];
    [self.protocolBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.top.equalTo(self);
        make.height.mas_equalTo(38);
        make.width.mas_lessThanOrEqualTo(Screen_W);
    }];
    // 协议按钮
    [self.protocolBgView addSubview:self.protocolBtn];
    [self.protocolBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.left.equalTo(self.protocolBgView);
        make.width.height.mas_equalTo(18);
    }];
    // 协议标题
    [self.protocolBgView addSubview:self.protocolLab];
    [self.protocolLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.protocolBtn.mas_right).mas_offset(6);
        make.centerY.right.equalTo(self.protocolBgView);
        make.height.mas_equalTo(18);
    }];
    // 注销
    [self addSubview:self.writeOffBtn];
    [self.writeOffBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.height.mas_equalTo(44);
        make.top.equalTo(self.protocolBgView.mas_bottom);
    }];
    self.writeOffBtn.enabled = NO;
}

#pragma mark - lazy

-(UIView *)protocolBgView{
    if (!_protocolBgView) {
        _protocolBgView = [UIView new];
    }
    return _protocolBgView;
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
        _protocolLab.font = GCFont_Regular(12);
        _protocolLab.text = @"我已确定同意";
    }
    return _protocolLab;
}

-(UIButton *)writeOffBtn{
    if (!_writeOffBtn) {
        _writeOffBtn = [UIButton new];
        GCViewRadius(_writeOffBtn, 10);
//        _writeOffBtn.backgroundColor = GCColor_Main;
        _writeOffBtn.enabled = NO;
        _writeOffBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
        [_writeOffBtn setTitle:@"注销" forState:0];
        [_writeOffBtn setTitleColor:UIColor.whiteColor forState:0];
        _writeOffBtn.titleLabel.font = GCFont_Regular(16);
        [_writeOffBtn addTarget:self action:@selector(writeOffClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _writeOffBtn;
}

#pragma mark - event
// 协议同意/不同意
-(void)protocolClicked:(UIButton *)button{
    button.selected = !button.isSelected;
    self.writeOffBtn.enabled = button.selected;
    self.writeOffBtn.backgroundColor = button.selected ? GCColorFromStringA(@"F53A67", 1) : GCColorFromStringA(@"F53A67", 0.3);
}
// 注销
-(void)writeOffClicked:(UIButton *)button{
    !self.writeOffClickActionHandler ?: self.writeOffClickActionHandler();
}
@end
