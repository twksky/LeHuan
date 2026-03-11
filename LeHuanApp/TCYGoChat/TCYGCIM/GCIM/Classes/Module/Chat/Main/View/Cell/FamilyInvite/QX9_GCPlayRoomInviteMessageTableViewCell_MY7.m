//
//  GCPlayRoomInviteMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/6/24.
//

#import "QX9_GCPlayRoomInviteMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCPlayRoomInviteMessageTableViewCell_MY7 ()

/** 家族头像 */
@property (nonatomic, strong) UIImageView        *avatarImgView;

/** 家族昵称 */
@property (nonatomic, strong) UILabel            *titleLb;

/** 描述文本 */
@property (nonatomic, strong) UILabel            *contentLb;

/** 底部文本 */
@property (nonatomic, strong) UILabel            *bottomLb;

/** 头部容器 */
@property (nonatomic, strong) UIView             *containView;

@end


@implementation QX9_GCPlayRoomInviteMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 容器
        _containView = UIView.new;
        _containView.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:0.4];
        [_containView roundCornerRadius:4 borderWidth:0 borderColor:nil];
        [self.boxView addSubview:_containView];
        
        // 头像
        _avatarImgView = [UIImageView new];
        _avatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarImgView.layer.cornerRadius = 4;
        _avatarImgView.layer.masksToBounds = YES;
        [self.containView addSubview:_avatarImgView];
        
        // 标题
        _titleLb = [[UILabel.new makeFont:GCFont_Semibold(14)] makeTextColor:GCColor_Text1];
        [self.containView addSubview:_titleLb];
        
        // contentLb
        _contentLb = [[[[UILabel.new makeFont:GCFont_Regular(11)] makeTextColor:GCColor_Text4] makeNumberOfLines:1] makeText:@"快来加入家族，一群帅哥美女陪你嗨~"];
        [self.containView addSubview:_contentLb];
        
        // 分割线
        UIView *lineView = [UIView.new makeBackgroundColor:GCColor_Line];
        [self.boxView addSubview:lineView];

        // bottomLb
        _bottomLb = [[[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:GCColor_Text3] makeNumberOfLines:2];
        [self.boxView addSubview:_bottomLb];
        
        //布局
        [_containView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.top.offset(10);
            make.right.offset(-10);
            make.height.offset(48);
        }];
        
        [_avatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.top.offset(4);
            make.width.height.offset(40);
        }];
        
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.avatarImgView.mas_right).offset(2);
            make.top.offset(4);
            make.right.offset(-4);
        }];
        
        [_contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(self.titleLb);
            make.bottom.offset(-4);
        }];
        
        [lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.offset(0);
            make.bottom.offset(-40);
            make.height.offset(0.5);
        }];
        
        [_bottomLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(self.containView);
            make.bottom.offset(-10);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    GCAudioRoomInviteMessageContent *content = data.content;
    self.titleLb.text = content.mode == GCRoomModeAuction ? @"邀请你加入关系拍拍" : @"邀请你加入心动交友";
    self.contentLb.text = content.name;
    [self.avatarImgView sd_setImageWithURL:[NSURL URLWithString:content.avatar ?: @""]  placeholderImage:PlaceholderImage_UserAvatar];

    // 拍拍房邀请消息
    if (content.mode == GCRoomModeAuction) {
        self.bottomLb.text = @"你想和TA成为什么关系？由你来决定！";
        self.titleLb.textColor = GCColorFromString(@"#5E309A");
        self.contentLb.textColor = [GCColorFromString(@"#5E309A") colorWithAlphaComponent:0.8];
    } else {
        self.bottomLb.text = @"快速组CP，你的心动对象在这等你！";
        self.titleLb.textColor = GCColorFromString(@"#5A2136");
        self.contentLb.textColor = [GCColorFromString(@"#7D2C49") colorWithAlphaComponent:0.8];
    }
}


@end

