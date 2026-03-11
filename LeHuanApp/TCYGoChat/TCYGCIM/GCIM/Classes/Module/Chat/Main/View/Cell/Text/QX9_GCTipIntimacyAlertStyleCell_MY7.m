//
//  QX9_GCTipIntimacyAlertStyleCell_MY7.m
//  GCIM
//
//  Created by Apple on 2023/12/1.
//

#import "QX9_GCTipIntimacyAlertStyleCell_MY7.h"

@interface QX9_GCTipIntimacyAlertStyleCell_MY7 ()

@property (nonatomic ,strong)UIButton *leftBtn;
@property (nonatomic, strong)UIButton *rightBtn;

@property (nonatomic, strong)UIButton *centerBtn;


@end
@implementation QX9_GCTipIntimacyAlertStyleCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setUpUI];
    }
    return self;
}


- (void)setUpUI
{
    [self.contentView addSubview:self.boxView];
    [self.boxView addSubview:self.textLb];
    
    CGFloat btnH = 40;
    if(Screen_W < 375){
        btnH = 35;
    }
    CGFloat btnW = 3.07*btnH;
    
    [self.boxView addSubview:self.leftBtn];
    [self.boxView addSubview:self.rightBtn];
    [self.boxView addSubview:self.centerBtn];
    
    [self.leftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.boxView.mas_bottom).offset(-10);
        make.right.equalTo(self.boxView.mas_centerX).offset(-5);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    [self.rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.leftBtn.mas_centerY);
        make.left.equalTo(self.boxView.mas_centerX).offset(5);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    CGFloat centerBtnW = 5.3*btnH;
    [self.centerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.boxView.mas_bottom).offset(-10);
        make.centerX.equalTo(self.boxView.mas_centerX);
        make.width.equalTo(@(centerBtnW));
        make.height.equalTo(@(btnH));
    }];
    
    [self.textLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(15);
        make.bottom.equalTo(self.rightBtn.mas_bottom).offset(-20);
        make.left.offset(15);
        make.right.offset(-15);
    }];
}

#pragma mark - btns

- (YYLabel *)textLb
{
    if(!_textLb){
        _textLb = [YYLabel new];
        CGFloat containerOffsetX = 35;
        CGFloat offsetX = 15;
        _textLb.frame = CGRectMake(15, 15, UIScreen.mainScreen.bounds.size.width-(containerOffsetX+offsetX)*2, 16);
        _textLb.textVerticalAlignment = YYTextVerticalAlignmentTop;
        _textLb.textAlignment = NSTextAlignmentLeft;
        _textLb.numberOfLines = 0;
        //_textLb.textColor = [UIColor colorWithHexString:@"#222222"];
        _textLb.textColor = GCColor_Text1;
        _textLb.font = GCFont_Regular(14);
    }
    return _textLb;
}



- (UIView *)boxView
{
    if(!_boxView){
        _boxView = UIView.new;
        _boxView.backgroundColor = [UIColor colorWithHexString:@"#fff2f7"];
        [_boxView roundCornerRadius:10 borderWidth:0 borderColor:nil];
    }
    return _boxView;
}

- (UIButton *)leftBtn
{
    if(!_leftBtn){
        _leftBtn = UIButton.new;
        [_leftBtn setImage:[GCIMModuleService imageNamed:@"im_intimacy_gift_btn"] forState:UIControlStateNormal];
        [_leftBtn addTarget:self action:@selector(leftAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _leftBtn;
}

- (UIButton *)rightBtn
{
    if(!_rightBtn){
        _rightBtn = UIButton.new;
        [_rightBtn setImage:[GCIMModuleService imageNamed:@"im_intimacy_video_btn"] forState:UIControlStateNormal];
        [_rightBtn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _rightBtn;
}


- (UIButton *)centerBtn
{
    if(!_centerBtn){
        _centerBtn = UIButton.new;
        [_centerBtn setImage:[GCIMModuleService imageNamed:@"im_intimacy_video_btn_big"] forState:UIControlStateNormal];
        [_centerBtn addTarget:self action:@selector(rightAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _centerBtn;
}


#pragma mark - actions
//赠送礼物
- (void)leftAction
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(didSelectShowGiftView:)]){
        [self.delegate didSelectShowGiftView:self];
    }
    
}

// 拨打视频
- (void)rightAction
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(didSelectedRtcOnMessageCell:withCallType:)]){
        [self.delegate didSelectedRtcOnMessageCell:self withCallType:GCCallTypeVideo];
    }
    
}


#pragma mark - data

- (void)updateContent {
    GCSystemMessageContent *content = self.data.content;
    
    if (content.attributeText.length) {
        self.textLb.text = nil;
        self.textLb.attributedText = content.attributeText;
        __weak typeof(self) weakSelf = self;
        content.tapLinkTypeAction = ^(GCServiceTipMessageModel *model) {
            if ([weakSelf.delegate respondsToSelector:@selector(messageCell:tapActionAtServiceTipsModel:)]) {
                [weakSelf.delegate messageCell:weakSelf tapActionAtServiceTipsModel:model];
            }
        };
    } else {
        self.textLb.attributedText = nil;
       // self.textLb.textColor = [UIColor colorWithHexString:@"#222222"];;
        self.textLb.textColor = GCColor_Text1;
        self.textLb.font = GCFont_Regular(14);
        self.textLb.text = content.text;
    }

}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    CGFloat cellH = data.style.cell_H;
    CGFloat leftH = (data.showCellTime ? (GCMessageStyle.time_H + GCMessageStyle.cell_space_H*2) : GCMessageStyle.cell_space_H);
    
    CGFloat box_H = cellH - leftH;
    CGFloat top = data.showCellTime ? GCMessageStyle.time_H + GCMessageStyle.cell_space_H : 0;
    
    [_boxView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(top);
        make.centerX.offset(0);
        make.width.offset(data.style.content_W);
        make.height.offset(box_H);
    }];
    
    [self updateContent];
    
    //达到亲密度等级
    if(data.contentType == GCSystemContentType_FemaleReachedIntimacyLevelAlert ){
        //女性角度
        self.leftBtn.hidden = YES;
        self.rightBtn.hidden = YES;
        self.centerBtn.hidden = NO;
    }else{
        //男性角度
        self.leftBtn.hidden = NO;
        self.rightBtn.hidden = NO;
        self.centerBtn.hidden = YES;
    }
}

@end
