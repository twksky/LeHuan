//
//  GCSeachLoactionCell.m
//  AFBrowser
//
//  Created by Apple on 2023/4/26.
//

#import "QX9_GCSeachLoactionCell_MY7.h"
#import "QX9_GCSearchLoactionModel_MY7.h"
#import "AttributedStringCommon.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCSeachLoactionCell_MY7 ()
@property (nonatomic, strong) UILabel *address;
@property (nonatomic, strong) UILabel *location;
@property (nonatomic, strong) UIImageView *checkIcon;
@property (nonatomic, strong) UIView *split;
@end

@implementation QX9_GCSeachLoactionCell_MY7

#pragma mark - life cycle
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.contentView.backgroundColor = [UIColor whiteColor];
        self.backgroundColor = [UIColor whiteColor];
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        
        [self.contentView addSubview:self.address];
        [_address mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.contentView).offset(16);
            make.top.equalTo(self.contentView).offset(15);
            make.right.equalTo(self.contentView).offset(- 34);
        }];
        
        [self.contentView addSubview:self.location];
        [_location mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.contentView).offset(16);
            make.bottom.equalTo(self.contentView).offset(- 15);
            make.right.equalTo(self.contentView).offset(- 36);
        }];
        
        [self.contentView addSubview:self.checkIcon];
        [_checkIcon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.equalTo(@18);
            make.height.equalTo(@15);
            make.right.equalTo(self.contentView).offset(- 16);
            make.centerY.equalTo(self.contentView);
        }];
        
        [self.contentView addSubview:self.split];
        [_split mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.equalTo(@1);
            make.left.equalTo(self.contentView).offset(16);
            make.right.equalTo(self.contentView).offset(- 16);
            make.bottom.equalTo(self.contentView);
        }];
    }
    return self;
}

#pragma mark - getter
- (UILabel *)address {
    if (!_address) {
        _address = [[UILabel alloc] init];
        _address.font = GCFont_Bold(16);
        _address.textColor = [UIColor colorWithHexString:@"0x333333"];
    }
    return _address;
}

- (UILabel *)location {
    if (!_location) {
        _location = [[UILabel alloc] init];
        _location.font = GCFont_Regular(14);
        _location.textColor = [UIColor colorWithHexString:@"0x999999"];
    }
    return _location;
}

- (UIView *)split {
    if (!_split) {
        _split = [[UIView alloc] init];
        _split.backgroundColor = [UIColor colorWithHexString:@"0xEDEDED"];
    }
    return _split;
}

- (UIImageView *)checkIcon {
    if (!_checkIcon) {
        _checkIcon = [[UIImageView alloc] initWithImage:[GCMineModuleService imageNamed:@"icon_location_check"]];
        _checkIcon.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _checkIcon;
}


- (void)updateCellData:(QX9_GCSearchLoactionModel_MY7 *)model keyword:(NSString *)keyword {
    self.checkIcon.hidden = !model.isSelected;
    
    self.address.attributedText = [AttributedStringCommon textAttributedString:model.name font:GCFont_Bold(16) textColor:[UIColor colorWithHexString:@"0x333333"] keyword:keyword keywordColor:GCColor_Main];
    
    self.location.attributedText = [AttributedStringCommon textAttributedString:model.locationInfo font:GCFont_Regular(14) textColor:[UIColor colorWithHexString:@"0x999999"] keyword:keyword keywordColor:GCColor_Main];
//    self.location.text = model.locationInfo;
}

@end
