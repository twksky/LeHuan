//
//  GCChatHotestAudioRoomView.m
//  GCIM
//
//  Created by xqh on 2022/5/5.
//

#import "QX9_GCChatHotestAudioRoomView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@implementation QX9_GCChatHotestAudioRoomView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(goToAudioRoom)];
        [self addGestureRecognizer:tap];
    }
    return self;
}


- (void)configSubviews {
    UIImageView *bgView = [UIImageView new];
    bgView.image = [GCIMModuleService imageNamed:@"im_chat_hotRoomBubble"];
    [self addSubview:bgView];
    [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.offset(0);
    }];
    
    UIImageView *avatarImgV = [UIImageView new];
    avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
    avatarImgV.backgroundColor = [[UIColor lightGrayColor] colorWithAlphaComponent:.4];
    [avatarImgV roundCornerRadius:2 borderWidth:0 borderColor:nil];
    avatarImgV.tag = 10000;
    [self addSubview:avatarImgV];
    
    [avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(6);
        make.top.offset(4+5);
        make.bottom.offset(-4);
        make.height.width.mas_equalTo(16);
    }];
    
    UILabel *labName = [UILabel new];
    labName.textColor = UIColor.whiteColor;
    labName.font = GCFont_Regular(11);
    labName.tag = 10001;
    [self addSubview:labName];
    
    [labName mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(avatarImgV.mas_right).offset(4);
        make.centerY.equalTo(avatarImgV.mas_centerY);
    }];
    
    UIButton *btnClose = [UIButton new];
    [btnClose setImage:[GCModuleService imageNamed:@"alertCloseWhite"] forState:UIControlStateNormal];
    [btnClose mwui_setEnlargeEdgeWithLen:5];
    [btnClose addTarget:self action:@selector(hide) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btnClose];
    
    [btnClose mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-6);
        make.width.height.mas_equalTo(12);
        make.centerY.equalTo(avatarImgV.mas_centerY);
        make.left.equalTo(labName.mas_right).offset(4);
    }];
    
}

- (void)attachDataWithName:(NSString *)name avatar:(NSString *)avatar roomId:(int64_t)roomId {
    _roomId = roomId;
    
    UIImageView *imgV = [self viewWithTag:10000];
    [imgV sd_setImageWithURL:[NSURL URLWithString:avatar]];
    
    UILabel *lab = [self viewWithTag:10001];
    lab.text = [NSString stringWithFormat:@"%@ 正在热聊中",name];
}

- (void)goToAudioRoom {
    if (self.roomId > 0) {
        if (_clickHandler) {
            _clickHandler(self.roomId);
        }
    }
    [self hide];
}

- (void)hide {
    [self removeFromSuperview];
}


@end
