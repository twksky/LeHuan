//
//  QX9_GCTipMessageAlertStyleCell_MY7.m
//  GCIM
//
//  Created by Apple on 2023/11/27.
//

#import "QX9_GCTipMessageAlertStyleCell_MY7.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCTipMessageAlertStyleCell_MY7 ()

@property (nonatomic ,strong)UIImageView *voiceBtn;
@property (nonatomic, strong)UIImageView *videoBtn;

@end

@implementation QX9_GCTipMessageAlertStyleCell_MY7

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
    
    [self.boxView addSubview:self.voiceBtn];
    [self.boxView addSubview:self.videoBtn];
    
    [self.voiceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.boxView.mas_bottom).offset(-10);
        make.right.equalTo(self.boxView.mas_centerX).offset(-5);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    [self.videoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.voiceBtn.mas_centerY);
        make.left.equalTo(self.boxView.mas_centerX).offset(5);
        make.width.equalTo(@(btnW));
        make.height.equalTo(@(btnH));
    }];
    
    [self.textLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(15);
        make.bottom.equalTo(self.videoBtn.mas_bottom).offset(-20);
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
        _textLb.textColor = [UIColor colorWithHexString:@"#222222"];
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


- (UIImageView *)voiceBtn
{
    if(!_voiceBtn){
        _voiceBtn = UIImageView.new;
        _voiceBtn.image = [GCIMModuleService imageNamed:@"im_tips_voice_btn"];
        _voiceBtn.userInteractionEnabled = YES;
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(voiceAction)];
        [_voiceBtn addGestureRecognizer:tap];
        
        UIImageView *icon = UIImageView.new;
        icon.image = [GCIMModuleService imageNamed:@"im_tips_voice_icon"];
        [_voiceBtn addSubview:icon];
        
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(_voiceBtn.mas_centerY).offset(2);
            make.centerX.equalTo(_voiceBtn.mas_centerX);
            make.height.equalTo(@(15));
            make.width.equalTo(@(16));
        }];
        
        UILabel *titleLb = UILabel.new;
        titleLb.font = GCFont(8);
        titleLb.textAlignment = NSTextAlignmentCenter;
        [_voiceBtn addSubview:titleLb];
        
        [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(icon.mas_bottom).offset(1);
            make.centerX.equalTo(_voiceBtn.mas_centerX);
            make.height.equalTo(@(10));
        }];
        titleLb.textColor = [UIColor whiteColor];
        
        if(MWCache.user.isFemale){
            titleLb.text = @"听他感的声音";
        }else{
            titleLb.text = @"听她感的声音";
        }
    }
    return _voiceBtn;
}


- (UIImageView *)videoBtn
{
    if(!_videoBtn){
        _videoBtn = UIImageView.new;
        _videoBtn.image = [GCIMModuleService imageNamed:@"im_tips_video_btn"];
        _videoBtn.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videoAction)];
        [_videoBtn addGestureRecognizer:tap];
        
        UIImageView *icon = UIImageView.new;
        icon.image = [GCIMModuleService imageNamed:@"im_tips_video_icon"];
        [_videoBtn addSubview:icon];
        
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(_videoBtn.mas_centerY).offset(2);
            make.centerX.equalTo(_videoBtn.mas_centerX);
            make.height.equalTo(@(15));
           // make.width.equalTo(@(16));
        }];
        
        UILabel *titleLb = UILabel.new;
        titleLb.font = GCFont(8);
        titleLb.textAlignment = NSTextAlignmentCenter;
        [_videoBtn addSubview:titleLb];
        
        [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(icon.mas_bottom).offset(1);
            make.centerX.equalTo(_videoBtn.mas_centerX);
            make.height.equalTo(@(10));
        }];
        titleLb.textColor = [UIColor whiteColor];
        
        if(MWCache.user.isFemale){
            titleLb.text = @"看他迷人的脸庞";
        }else{
            titleLb.text = @"看她迷人的脸庞";
        }
    }
    return _videoBtn;
}







#pragma mark - actions

- (void)voiceAction
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(didSelectedRtcOnMessageCell:withCallType:)]){
        [self.delegate didSelectedRtcOnMessageCell:self withCallType:GCCallTypeAudio];
    }
}

- (void)videoAction
{
    if(self.delegate && [self.delegate respondsToSelector:@selector(didSelectedRtcOnMessageCell:withCallType:)]){
        [self.delegate didSelectedRtcOnMessageCell:self withCallType:GCCallTypeVideo];
    }
}



#pragma mark - data

- (void)updateContent {
    GCSystemMessageContent *content = self.data.content;
    /*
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
        self.textLb.textColor = [UIColor colorWithHexString:@"#222222"];;
        self.textLb.font = GCFont_Regular(14);
        self.textLb.text = content.text;
    }*/
    
    self.textLb.textColor = [UIColor colorWithHexString:@"#222222"];;
    self.textLb.font = GCFont_Regular(14);
    self.textLb.text = content.text;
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
}

@end
