//
//  GCSexAgeTagView.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//

#import "QX9_GCSexAgeTagView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIColor+YYAdd.h"
#import <GCPublic/GCIMModuleService.h>

@interface QX9_GCSexAgeTagView_MY7 ()
@property (nonatomic, strong) UIImageView *iconView;
@property (nonatomic, strong) UILabel *textLabel;
@end

@implementation QX9_GCSexAgeTagView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 7;
        [self addSubview:self.iconView];
        [self addSubview:self.textLabel];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(12, 12));
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(2);
        }];
        [self.textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(13);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-1);
        }];
    }
    return self;
}

/// 设置样式和内容
/// @param sexType 性别
/// @param age 年龄
- (void)reloadViewWithSexType:(GCSexTagType)sexType age:(NSString *)age {
    self.textLabel.text = age;
    if (sexType == GCSexTagTypeMale) {
        self.backgroundColor = [UIColor colorWithRGB:0x2C7AEF alpha:0.5];
        self.iconView.image = [GCIMModuleService imageNamed:@"friend_icon_male"];
    } else {
        self.backgroundColor = [UIColor colorWithRGB:0xF53A67 alpha:0.5];
        self.iconView.image = [GCIMModuleService imageNamed:@"friend_icon_female"];
    }
}

#pragma mark -Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCIMModuleService imageNamed:@"friend_icon_male"];
    }
    return _iconView;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.font = [UIFont systemFontOfSize:8];
        _textLabel.textColor = UIColor.whiteColor;
    }
    return _textLabel;
}

@end
