//
//  GCMomentMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/3/24.
//

#import "QX9_GCMomentMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCMomentMessageTableViewCell_MY7 ()

/** 家族头像 */
@property (nonatomic, strong) UIImageView        *momentAvatarImgView;

/** 描述文本 */
@property (nonatomic, strong) UILabel            *contentLb;

@end


@implementation QX9_GCMomentMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 家族头像
        _momentAvatarImgView = [UIImageView new];
        _momentAvatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        _momentAvatarImgView.layer.cornerRadius = 8;
        _momentAvatarImgView.layer.masksToBounds = YES;
        [self.boxView addSubview:_momentAvatarImgView];
        
        // contentLb
        _contentLb = [[[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:GCColor_Text1] makeNumberOfLines:2];
        [self.boxView addSubview:_contentLb];
        
        //布局
        [_momentAvatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.top.offset(10);
            make.width.height.offset(44);
        }];
        
        [_contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.momentAvatarImgView.mas_right).offset(8);
            make.centerY.offset(0);
            make.right.offset(-10);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    GCMomentMessageContent *content = data.content;
    [self.momentAvatarImgView sd_setImageWithURL:[NSURL URLWithString:content.pic ?: @""]  placeholderImage:PlaceholderImage_Default];
    self.contentLb.text = content.text;
}


@end
