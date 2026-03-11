//
//  GCRtcMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/28.
//

#import "QX9_GCRtcMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRtcMessageTableViewCell_MY7 ()

/** 用户头像 */
@property (nonatomic, strong) UIButton     *avaterBtn;

/** 通话时长标题 */
@property (nonatomic, strong) UILabel      *titleLb;

/** 通话时长文本 */
@property (nonatomic, strong) UILabel      *durationLb;


/** 背景容器 */
@property (nonatomic, strong) UIView      *bottomBoxView;

/** 内容文本 */
@property (nonatomic, strong) YYLabel     *bottomTextLb;


@end


@implementation QX9_GCRtcMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 头像
        self.avaterBtn = [UIButton new];
        self.avaterBtn.backgroundColor = GCColor_Line;
        [self.avaterBtn roundCornerRadius:30 borderWidth:3 borderColor:UIColor.whiteColor];
        [self.avaterBtn addTarget:self action:@selector(avatarAction) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:self.avaterBtn];
        
        // 添加长按手势
        UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
        [longPress setMinimumPressDuration:0.4f];
        [self.avaterBtn addGestureRecognizer:longPress];
        
        // 标题
        self.titleLb = [[UILabel.new makeFont:GCFont_Regular(10)] makeTextColor:UIColor.whiteColor];;
        [self.contentView addSubview:self.titleLb];
        
        // 时长
        self.durationLb = [[UILabel.new makeFont:GCFont_Regular(8)] makeTextColor:UIColor.whiteColor];;
        [self.contentView addSubview:self.durationLb];
        
        
        
    }
    return self;
}

- (UIView *)bottomBoxView
{
    if(!_bottomBoxView){
        _bottomBoxView = UIView.new;
        _bottomBoxView.backgroundColor = [GCColor_Text1 colorWithAlphaComponent:0.3];
        [_bottomBoxView roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_bottomBoxView];
    }
    return _bottomBoxView;
}

- (YYLabel *)bottomTextLb
{
    if(!_bottomTextLb){
        _bottomTextLb = [YYLabel new];
        CGFloat containerOffsetX = 35;
        CGFloat offsetX = 15;
        _bottomTextLb.frame = CGRectMake(50, 5, UIScreen.mainScreen.bounds.size.width-(50)*2, 16);
        _bottomTextLb.textVerticalAlignment = YYTextVerticalAlignmentTop;
        _bottomTextLb.textAlignment = NSTextAlignmentLeft;
        _bottomTextLb.numberOfLines = 0;
        _bottomTextLb.textColor = UIColor.whiteColor;
        _bottomTextLb.font = GCFont_Regular(14);
        [self.bottomBoxView addSubview:self.bottomTextLb];
        [_bottomTextLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(5);
            make.bottom.offset(-5);
            make.left.offset(12);
            make.right.offset(-12);
        }];
    }
    return _bottomTextLb;
}



- (void)updateBottomViewWithmsg:(GCMessage*)data
{
    GCRtcMessageContent *content = data.content;
    if(![content showPointOrIntimacy]){
        
        if(_bottomBoxView){
            _bottomBoxView.hidden = YES;
        }
        
        return;
    }
    self.bottomBoxView.hidden = NO;
    
    CGFloat rtc_contentH = data.style.rtc_contentH;
    
    
    [self.bottomBoxView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avaterBtn.mas_bottom).offset(15);
        make.centerX.offset(0);
        make.width.equalTo(@(data.style.content_W));
        make.height.equalTo(@(rtc_contentH));
    }];
    
   // self.bottomTextLb.text = nil;
    self.bottomTextLb.attributedText = content.attributeText;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    [self.avaterBtn sd_setImageWithURL:[NSURL URLWithString:[self.chatVm.conversation.user.avatar gc_imageUrlWithQuality:20] ?: @""] forState:UIControlStateNormal placeholderImage:PlaceholderImage_UserAvatar];
    self.avaterBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
    GCRtcMessageContent *content = data.content;
    if (content.event == GCRtcEventHangup) {
        // 正常通话挂断，展示时长
        if (content.callType == GCCallTypeAudio || content.callType == GCCallTypeAudioMatch || content.callType == GCCallTypeAudioEnergy) {
            self.titleLb.text = @"语音通话时长";
        } else {
            self.titleLb.text = @"视频通话时长";
        }
    } else {
        if (content.callType == GCCallTypeAudio || content.callType == GCCallTypeAudioMatch || content.callType == GCCallTypeAudioEnergy) {
            self.titleLb.text = @"语音通话";
        } else {
            self.titleLb.text = @"视频通话";
        }
    }
    self.durationLb.text = content.displayContent;

    
    // 布局
    CGFloat top = data.showCellTime ? (GCMessageStyle.cell_space_H + GCMessageStyle.time_H) : 0;
    [self.avaterBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(top);
        make.centerX.offset(0);
        make.height.width.offset(60);
    }];
    
    if (content.isCaller) {
        
        self.titleLb.textAlignment = self.durationLb.textAlignment = NSTextAlignmentLeft;
        [self.titleLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.avaterBtn).offset(15);
            make.left.equalTo(self.avaterBtn.mas_right).offset(10);
        }];
        
        [self.durationLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.avaterBtn.mas_bottom).offset(-15);
            make.left.equalTo(self.titleLb);
        }];
    } else {
        
        self.titleLb.textAlignment = self.durationLb.textAlignment = NSTextAlignmentRight;
        [self.titleLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.avaterBtn).offset(15);
            make.right.equalTo(self.avaterBtn.mas_left).offset(-10);
        }];
        
        [self.durationLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.avaterBtn.mas_bottom).offset(-15);
            make.right.equalTo(self.titleLb);
        }];
    }
    
    [self updateBottomViewWithmsg:data];
}


#pragma mark - 点击头像
- (void)avatarAction {
    if ([self.delegate respondsToSelector:@selector(didSelectedRtcOnMessageCell:)]) {
        [self.delegate didSelectedRtcOnMessageCell:self];
    }
}


#pragma mark - 长按手势
- (void)longPressAction:(UILongPressGestureRecognizer *)longPress {
    if ([self.delegate respondsToSelector:@selector(messageCell:longPressGestureActionOnBoxView:)]) {
        [self.delegate messageCell:self longPressGestureActionOnBoxView:longPress];
    }
}


@end
