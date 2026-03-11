//
//  GCMessageBottomView.m
//  GCIM
//
//  Created by alfie on 2022/2/8.
//

#import "QX9_GCMessageBottomView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCMessage+Logic.h>

@interface QX9_GCMessageBottomView_MY7 ()

/** 积分Icon */
@property (nonatomic, strong) UIImageView  *pointImgView;

/** 积分文本 */
@property (nonatomic, strong) UILabel      *pointLb;

/** 消息 */
@property (nonatomic, strong) GCMessage    *data;
@end


@implementation QX9_GCMessageBottomView_MY7

- (UIImageView *)pointImgView {
    if (!_pointImgView) {
        _pointImgView = UIImageView.new;
        _pointImgView.image = [GCIMModuleService imageNamed:@"im_chat_message_coin"];
        [self addSubview:_pointImgView];
        [_pointImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.centerY.offset(0);
            make.width.height.offset(12);
        }];
    }
    return _pointImgView;
}

- (UILabel *)pointLb {
    if (!_pointLb) {
        _pointLb = [UILabel.new makeFont:GCFont_Regular(10)];
        [_pointLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
        [self addSubview:_pointLb];
        [_pointLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.pointImgView.mas_right).offset(3);
            make.right.offset(0);
            make.centerY.equalTo(self.pointImgView);
        }];
    }
    return _pointLb;
}


#pragma mark - 绑定消息
- (void)attachData:(GCMessage *)data {
    self.data = data;
    [self updatePoint];
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    [self.KVOController observe:data keyPath:MWProperty(data, realPoint) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updatePoint];
    }];
}

/// 更新积分
- (void)updatePoint {
    GCMessage *data = self.data;
    // 不展示积分
    if (!data.style.showBottom || !MWCache.userSetting.common.showPoint) {
        self.hidden = YES;
        return;
    }
    // 展示积分
    self.hidden = NO;
    // 未回复状态
    if (!data.realPoint || data.realPoint.length <= 0) {
        self.pointLb.textColor = GCColor_Yellow;
        self.pointLb.text = [NSString stringWithFormat:@"即时回复最多+%@积分", data.pointNum2];
        return;
    }
    
    if (data.realPoint.floatValue > 0) {
        // 已回复，展示实际获取的积分
        self.pointLb.textColor = GCColor_Yellow;
        self.pointLb.text = [NSString stringWithFormat:@"+%@积分", data.realPoint];
    } else {
        // 回复太迟
        self.pointLb.textColor = GCColor_Text4;
        self.pointLb.text = @"回复太迟，未获得积分";
    }
}

@end
