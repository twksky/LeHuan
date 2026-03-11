//
//  GCAssistantActivityMessageCell.m
//  GCIM
//
//  Created by xqh on 2022/6/8.
//

#import "QX9_GCAssistantActivityMessageCell_MY7.h"

@implementation QX9_GCAssistantActivityMessageCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.picImgV = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 260, 100)];
        self.picImgV.image = PlaceholderImage_Default;
        self.picImgV.contentMode = UIViewContentModeScaleAspectFill;
        self.picImgV.clipsToBounds = YES;
        [self.picImgV roundCornerRadius:@[@2,@0,@0,@4]];
        [self.boxView addSubview:self.picImgV];
        
        self.titleLab = [UILabel new];
        self.titleLab.font = GCFont_Regular(14);
        self.titleLab.textColor = GCColor_Text1;
        self.titleLab.numberOfLines = 2;
        [self.boxView addSubview:self.titleLab];
        
        self.desLab = [UILabel new];
        self.desLab.font = GCFont_Regular(11);
        self.desLab.textColor = GCColor_Text4;
        self.desLab.numberOfLines = 1;
        [self.boxView addSubview:self.desLab];

        [self.picImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.offset(0);
            make.height.mas_equalTo(100);
        }];
        
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.picImgV.mas_bottom).offset(4);
            make.left.offset(10);
            make.right.offset(-10);
        }];
        
        [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.titleLab.mas_bottom);
            make.left.right.equalTo(self.titleLab);
        }];
        
    }
    return self;
}


- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    
    [super attachData:data atIndexPath:indexPath];
    
    GCAssistantMessageContent *content = data.content;
    self.titleLab.text = content.title;
    self.desLab.text = content.subTitle;
    [self.picImgV sd_setImageWithURL:[NSURL URLWithString:content.coverImg]];
}


@end
