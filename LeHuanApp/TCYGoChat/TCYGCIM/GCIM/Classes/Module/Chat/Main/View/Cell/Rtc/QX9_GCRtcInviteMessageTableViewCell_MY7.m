//
//  GCRtcInviteMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/5/11.
//

#import "QX9_GCRtcInviteMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRtcInviteMessageTableViewCell_MY7 ()

/** 标题 */
@property (nonatomic, strong) UILabel            *titileLb;

/** 描述文本 */
@property (nonatomic, strong) UILabel            *contentLb;

/** 底部按钮 */
@property (nonatomic, strong) UIButton           *bottomBtn;

@end


@implementation QX9_GCRtcInviteMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 标题
        _titileLb = [[UILabel.new makeFont:GCFont_Semibold(14)] makeTextColor:[UIColor colorWithHexString:@"#5A2136"]];
        [self.boxView addSubview:_titileLb];
        
        // contentLb
        _contentLb = [[[UILabel.new makeFont:GCFont_Regular(11)] makeTextColor:[UIColor colorWithHexString:@"#7D2C49"]] makeNumberOfLines:2];
        [self.boxView addSubview:_contentLb];
        
        // 底部按钮
        _bottomBtn = [[[[[UIButton.new makeTitle:@""] makeTitleFont:GCFont_Regular(14)] makeTitleColor:UIColor.whiteColor] makeImage:[GCIMModuleService imageNamed:@"im_chat_message_rtcInvite_start"]] makeBackgroundColor:GCColor_Main];
        _bottomBtn.userInteractionEnabled = NO;
        [_bottomBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self.boxView addSubview:_bottomBtn];
        
        //布局
        [_titileLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.top.offset(10);
            make.right.offset(-10);
        }];
        
        [_contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(self.titileLb);
            make.top.equalTo(self.titileLb.mas_bottom).offset(3);
        }];
        
        [_bottomBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.height.offset(30);
            make.right.bottom.offset(-10);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    GCRtcMessageContent *content = data.content;
    if (data.isSender) {
        if (content.callType == GCCallTypeAudio) {
            self.titileLb.text = @"已邀请对方语音通话";
            self.contentLb.text = @"快来跟我聊天吧，语音通话可以更加了解我~";
        } else {
            self.titileLb.text = @"已邀请对方视频通话";
            self.contentLb.text = @"快来跟我聊天吧，视频通话可以更加了解我~";
        }
        self.bottomBtn.hidden = YES;
    } else {
        if (content.callType == GCCallTypeAudio) {
            self.titileLb.text = @"对方向你发起语音通话";
            self.contentLb.text = @"快来跟我聊天吧，语音通话可以更加了解我~";
        } else {
            self.titileLb.text = @"对方向你发起视频通话";
            self.contentLb.text = @"快来跟我聊天吧，视频通话可以更加了解我~";
        }
        self.bottomBtn.hidden = NO;
        [self.bottomBtn setTitle:content.callType == GCCallTypeAudio ? @"发起语音通话" : @"发起视频通话" forState:(UIControlStateNormal)];
    }
}


@end
