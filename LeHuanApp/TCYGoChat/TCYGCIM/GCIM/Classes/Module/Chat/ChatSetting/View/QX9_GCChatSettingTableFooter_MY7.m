//
//  GCChatSettingTableFooter.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/18.
//

#import "QX9_GCChatSettingTableFooter_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCChatSettingTableFooter_MY7 ()
//按钮
@property (nonatomic, strong) UIButton *btn;
@end

@implementation QX9_GCChatSettingTableFooter_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.btn];
        [self.btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(50);
        }];
    }
    return self;
}

- (void)reloadWithType:(GCChatSettingTableFooterType)type clickHandler:(void(^)(void))clickHandler {
    self.clickHandler = clickHandler;
    if (type == GCChatSettingTableFooterTypePayAttention) {
        self.btn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        [self.btn setTitle:@"关注" forState:UIControlStateNormal];
        [self.btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];

    } else if (type == GCChatSettingTableFooterTypeCancelAttention) {
        self.btn.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        [self.btn setTitle:@"取消关注" forState:UIControlStateNormal];
        [self.btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    }
}

//点击事件
- (void)clickAction {
    !self.clickHandler ?: self.clickHandler();
}

#pragma mark - Getter

- (UIButton *)btn {
    if (!_btn) {
        _btn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_btn setTitle:@"关注" forState:UIControlStateNormal];
        [_btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _btn.titleLabel.font = GCFont_Medium(16);
        _btn.backgroundColor = [UIColor colorWithHexString:@"#F53A67"];
        _btn.layer.cornerRadius = 10.0f;
        [_btn addTarget:self action:@selector(clickAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _btn;
}

@end
