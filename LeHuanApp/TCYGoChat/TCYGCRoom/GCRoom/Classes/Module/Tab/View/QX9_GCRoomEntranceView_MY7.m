//
//  GCRoomEntranceView.m
//  GCRoom
//
//  Created by HuanZheng on 2022/6/20.
//

#import "QX9_GCRoomEntranceView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCRoomEntranceView_MY7()
//图标
@property (nonatomic, strong) UIImageView *iconView;
//标题
@property (nonatomic, strong) UILabel *titleLabel;
@end

@implementation QX9_GCRoomEntranceView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 17.f;
        [self addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.left.mas_equalTo(20);
            make.centerY.mas_equalTo(0);
        }];
        [self addSubview:self.titleLabel];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(41);
            make.right.mas_lessThanOrEqualTo(-15);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

- (void)tapAction {
    !self.didClickHandler ?: self.didClickHandler();
}

- (void)setHasMyRoom:(BOOL)hasMyRoom {
    _hasMyRoom = hasMyRoom;
    self.backgroundColor = hasMyRoom ? GCColorFromString(@"#7B3AF6") : GCColorFromString(@"#F53A67");
    self.titleLabel.text = hasMyRoom ? @"我的房间" : @"创建房间";
    self.iconView.image = [GCRoomModuleService imageNamed:hasMyRoom ? @"room_icon_my_room" : @"room_icon_add"];
}

- (NSString *)showText {
    return self.titleLabel.text;
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(14);
        _titleLabel.textColor = UIColor.whiteColor;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _titleLabel;
}

@end
