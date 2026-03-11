//
//  GCRoomBannedView.m
//  GCRoom
//
//  Created by alfie on 2022/6/30.
//

#import "QX9_GCRoomBannedView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRoomBannedView_MY7 ()

/** 图片 */
@property (nonatomic, strong) UIImageView        *imageView;

/** 标题 */
@property (nonatomic, strong) UILabel            *titleLb;

/** 描述文本 */
@property (nonatomic, strong) UILabel            *msgLb;

@end


@implementation QX9_GCRoomBannedView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        self.backgroundColor = UIColor.whiteColor;
        
        // 返回按钮
//        _backBtn = [UIButton.new makeImage:[GCModuleService imageNamed:@"icon_arrow_left_black"]];
//        [self addSubview:_backBtn];
        
        // 图片
        _imageView = UIImageView.new;
        _imageView.image = [GCRoomModuleService imageNamed:@"room_banned"];
        [self addSubview:_imageView];
        
        // 标题
        _titleLb = [[[[UILabel.new makeText:@"房间封禁"] makeTextColor:GCColor_Text1] makeFont:GCFont_Semibold(22)] makeAlignment:(NSTextAlignmentCenter)];
        [self addSubview:_titleLb];
        
        // 副标题
        _msgLb = [[[[UILabel.new makeTextColor:GCColor_Text4] makeFont:GCFont_Regular(14)] makeAlignment:(NSTextAlignmentCenter)] makeNumberOfLines:0];
        [self addSubview:_msgLb];

        // 布局
        [_backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(0);
            make.top.offset(StatusBar_H);
            make.height.offset(44);
            make.width.offset(62);
        }];
        
        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.top.offset(NaviBar_H + 110);
            make.width.height.offset(80);
        }];
        
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.top.equalTo(self.imageView.mas_bottom).offset(16);
        }];
        
        [_msgLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.width.offset(250);
            make.top.equalTo(self.titleLb.mas_bottom).offset(16);
        }];
    }
    return self;
}

/// 封禁原因
- (void)attachBannedReason:(NSString *)reason {
    self.msgLb.text = [NSString stringWithFormat:@"该语聊房暂被封禁，原因为\n%@ 若要申诉请联系客服", reason];
    [self.msgLb attributeWithSubString:reason font:nil color:GCColor_Main];
}


@end
