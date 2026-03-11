//
//  GCFamilyInviteMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/3/23.
//

#import "QX9_GCFamilyInviteMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCFamilyInviteMessageTableViewCell_MY7 ()

/** 家族头像 */
@property (nonatomic, strong) UIImageView        *familyAvatarImgView;

/** 家族昵称 */
@property (nonatomic, strong) UILabel            *familyNameLb;

/** 描述文本 */
@property (nonatomic, strong) UILabel            *contentLb;

/** 底部文本 */
@property (nonatomic, strong) UILabel            *bottomLb;

@end


@implementation QX9_GCFamilyInviteMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 家族头像
        _familyAvatarImgView = [UIImageView new];
        _familyAvatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        _familyAvatarImgView.layer.cornerRadius = 8;
        _familyAvatarImgView.layer.masksToBounds = YES;
        [self.boxView addSubview:_familyAvatarImgView];
        
        // 家族名称
        _familyNameLb = [[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:GCColor_Text1];
        [self.boxView addSubview:_familyNameLb];
        
        // contentLb
        _contentLb = [[[[UILabel.new makeFont:GCFont_Regular(11)] makeTextColor:GCColor_Text4] makeNumberOfLines:2] makeText:@"快来加入家族，一群帅哥美女陪你嗨~"];
        [self.boxView addSubview:_contentLb];
        
        // 分割线
        UIView *lineView = [UIView.new makeBackgroundColor:GCColor_Line];
        [self.boxView addSubview:lineView];

        // bottomLb
        _bottomLb = [[UILabel.new makeFont:GCFont_Regular(11)] makeAlignment:(NSTextAlignmentCenter)];
        [self.boxView addSubview:_bottomLb];
        
        //布局
        [_familyAvatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.top.offset(10);
            make.width.height.offset(44);
        }];
        
        [_familyNameLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.familyAvatarImgView.mas_right).offset(8);
            make.top.offset(10);
            make.right.offset(-10);
        }];
        
        [_contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(self.familyNameLb);
            make.top.equalTo(self.familyNameLb.mas_bottom).offset(3);
        }];
        
        [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.offset(0);
            make.bottom.offset(-40);
            make.height.offset(0.5);
        }];
        
        [_bottomLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.bottom.offset(-10);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    // 家族邀请消息
    if (data.msgType == GCMessageType_FamilyInvite) {
        GCFamilyInviteMessageContent *content = data.content;
        [self.familyAvatarImgView sd_setImageWithURL:[NSURL URLWithString:content.avatar ?: @""]  placeholderImage:PlaceholderImage_UserAvatar];
        self.familyNameLb.text = content.name;
        self.contentLb.text = @"快来加入家族，一群帅哥美女陪你嗨~";
        if (data.isSender) {
            self.bottomLb.text = @"邀请你加入家族";
            self.bottomLb.textColor = GCColor_Text1;
        } else {
            self.bottomLb.text = @"立即加入";
            self.bottomLb.textColor = GCColor_Main;
        }
        return;
    }
    
    // 语聊房邀请消息
    GCAudioRoomInviteMessageContent *content = data.content;
    [self.familyAvatarImgView sd_setImageWithURL:[NSURL URLWithString:content.avatar ?: @""]  placeholderImage:PlaceholderImage_UserAvatar];
    self.familyNameLb.text = content.name;
    self.contentLb.text = @"我在这呢，点进房间来找我玩吧~";
    self.bottomLb.text = @"立即加入语聊房";
    if (data.isSender) {
        self.bottomLb.textColor = GCColor_Text1;
    } else {
        self.bottomLb.textColor = GCColor_Main;
    }
}


@end
