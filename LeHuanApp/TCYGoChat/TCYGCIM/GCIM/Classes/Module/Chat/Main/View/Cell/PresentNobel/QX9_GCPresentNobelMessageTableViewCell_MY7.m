//
//  GCPresentNobelMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/3/23.
//

#import "QX9_GCPresentNobelMessageTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCPresentNobelMessageTableViewCell_MY7 ()

/** 贵族icon */
@property (nonatomic, strong) UIImageView        *imgView;

/** 标题文本 */
@property (nonatomic, strong) UILabel            *titleLb;

/** 描述文本 */
@property (nonatomic, strong) UILabel            *contentLb;

/** 背景框 */
@property (nonatomic, strong) UIView             *contentBackgroundView;

@end


@implementation QX9_GCPresentNobelMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        // 标题
        _titleLb = [[[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:GCColor_Text1] makeNumberOfLines:2];
        [self.boxView addSubview:_titleLb];
        
        // 内容背景框
        _contentBackgroundView = UIView.new;
        [_contentBackgroundView roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.boxView addSubview:_contentBackgroundView];
        
        // contentLb
        _contentLb = [[UILabel.new makeFont:GCFont_Regular(11)] makeTextColor:GCColor_Text3];
        [_contentBackgroundView addSubview:_contentLb];

        // 贵族icon
        _imgView = [UIImageView new];
        _imgView.contentMode = UIViewContentModeScaleAspectFill;
        [_contentBackgroundView addSubview:_imgView];
        
        // 布局
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(14);
            make.right.offset(-14);
            make.top.offset(10);
        }];
        
        [_contentBackgroundView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(10);
            make.right.offset(-10);
            make.height.offset(44);
            make.bottom.offset(-10);
        }];
        
        [_contentLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(12);
            make.centerY.offset(0);
            make.right.offset(-56);
        }];
        
        [_imgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-12);
            make.centerY.offset(0);
            make.width.height.offset(44);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
        
    GCPresentNobelMessageContent *content = data.content;
    [self.imgView sd_setImageWithURL:[NSURL URLWithString:content.icon ?: @""]  placeholderImage:PlaceholderImage_Default];
    self.titleLb.text = content.title;
    self.contentLb.text = content.desc;
    // 设置背景
    NSArray *colors;
    switch (content.nobleId) {
            // 骑士
        case GCNobelLevelKnight: {
            colors = @[GCColorFromStringA(@"#DAE1EA", 0.31),GCColorFromStringA(@"#657487", 0.17)];
        }
            break;
            // 子爵
        case GCNobelLevelViscount:
            colors = @[GCColorFromStringA(@"#FED08B", 0.24),GCColorFromStringA(@"#E57115", 0.22)];
            break;
            // 伯爵
        case GCNobelLevelEarl:
            colors = @[GCColorFromStringA(@"#8BFEE2", 0.24),GCColorFromStringA(@"#15E568", 0.19)];
            break;
            // 侯爵
        case GCNobelLevelMarquess:
            colors = @[GCColorFromStringA(@"#4C6BDB", 0.15),GCColorFromStringA(@"#4CB9DB", 0.13)];
            break;
            // 公爵
        case GCNobelLevelDuke:
            colors = @[GCColorFromStringA(@"#A94CDB", 0.13),GCColorFromStringA(@"#DB4C7F", 0.06)];
            break;
            // 国外
        case GCNobelLevelKing:
            colors = @[GCColorFromStringA(@"#DAE1EA", 0.31),GCColorFromStringA(@"#657487", 0.17)];
            break;
        default:
            return;
    }
    UIImage *image = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(170, 44) cornerRadiusArray:nil];
    self.contentBackgroundView.layer.contents = (__bridge id)image.CGImage;
}


@end
