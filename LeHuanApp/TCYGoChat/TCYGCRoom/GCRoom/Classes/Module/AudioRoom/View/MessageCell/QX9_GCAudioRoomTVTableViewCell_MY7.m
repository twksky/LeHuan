//
//  GCAudioRoomTVTableViewCell.m
//  GCRoom
//
//  Created by xqh on 2022/6/27.
//

#import "QX9_GCAudioRoomTVTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCAudioRoomTVTableViewCell_MY7 ()

@property (nonatomic, strong) YYLabel              *textLb;

@end

@implementation QX9_GCAudioRoomTVTableViewCell_MY7


#pragma mark - 构造
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {

        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.backgroundColor = UIColor.clearColor;
        
        UIView *bgView = [UIView new];
        [bgView roundCornerRadius:10 borderWidth:2 borderColor:GCColorFromString(@"#EE61B7")];
        bgView.backgroundColor = GCColorFromStringA(@"#8265BF", .5);
        [self.contentView addSubview:bgView];
        [bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(5);
            make.leading.offset(10);
            make.trailing.offset(-5 - GCScaleFloat(92));
            make.bottom.offset(-10);
        }];
        
        UIImageView *tvImageV = [UIImageView new];
        tvImageV.image = [GCRoomModuleService imageNamed:@"room_tv"];
        [bgView addSubview:tvImageV];
        [tvImageV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(7);
            make.leading.offset(10);
            make.width.height.mas_equalTo(16);
        }];
        
        UILabel *lab = [UILabel new];
        lab.text = [NSString stringWithFormat:@"%@头条",kAppName];
        lab.textColor = [UIColor.whiteColor colorWithAlphaComponent:.9];
        lab.font = GCMessageStyle.room_font;
        [bgView addSubview:lab];
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(tvImageV.mas_centerY);
            make.leading.equalTo(tvImageV.mas_trailing).offset(2);
        }];
        ///去围观
        UIButton *onlookBtn = [UIButton new];
        [onlookBtn setTitle:@"去围观" forState:UIControlStateNormal];
        [onlookBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        [onlookBtn setContentEdgeInsets:UIEdgeInsetsMake(2, 6, 2, 6)];
        [onlookBtn setBackgroundColor:UIColor.whiteColor];
        onlookBtn.titleLabel.font = GCFont_Regular(11);
        [onlookBtn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [onlookBtn addTarget:self action:@selector(goOnlookAction:) forControlEvents:UIControlEventTouchUpInside];
        [bgView addSubview:onlookBtn];
        [onlookBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(7);
            make.trailing.offset(-10);
            make.height.mas_equalTo(16);
        }];
        
        //文本
        _textLb = YYLabel.new;
        _textLb.numberOfLines = 0;
        _textLb.font = GCMessageStyle.room_font;
        _textLb.textColor = GCColor_Yellow;
        _textLb.lineBreakMode = NSLineBreakByCharWrapping;
        [_textLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
        [bgView addSubview:_textLb];
        [_textLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(tvImageV.mas_bottom).offset(3);
            make.leading.offset(10);
            make.trailing.offset(-10);
            make.bottom.offset(-6);
        }];
    }
    return self;
}


- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    self.data = data;
    self.textLb.attributedText = self.data.displayRoomContent;
    [self.textLb mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.offset(data.style.content_H);
    }];
    [self addKVO];

}

#pragma mark - KVO
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    [self.KVOController observe:self.data keyPath:MWProperty(self.data, displayRoomContent) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        weakSelf.textLb.attributedText = weakSelf.data.displayRoomContent;
    }];
}

#pragma mark -

- (void)goOnlookAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(messageCellDidSelectOnLook:)]) {
        [self.delegate messageCellDidSelectOnLook:self];
    }
}

@end
