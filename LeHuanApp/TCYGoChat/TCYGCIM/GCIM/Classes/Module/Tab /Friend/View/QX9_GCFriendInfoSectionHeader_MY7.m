//
//  GCFriendInfoSectionHeader.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/18.
//

#import "QX9_GCFriendInfoSectionHeader_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCFriendInfoSectionHeader_MY7 ()
@property (nonatomic, strong) UILabel *titleLabel;
@end

@implementation QX9_GCFriendInfoSectionHeader_MY7

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        [self.contentView addSubview:self.titleLabel];
        self.contentView.backgroundColor = [UIColor colorWithHexString:@"#2f2f31" alpha:0.05];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.bottom.mas_equalTo(0);
            make.right.mas_equalTo(-50);
        }];
    }
    return self;
}

- (void)reloadHeaderWithTitle:(NSString *)title {
    self.titleLabel.text = title;
}

#pragma mark - Getter

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Medium(12);
        _titleLabel.textColor = GCColor_Text4;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _titleLabel;
}

@end
