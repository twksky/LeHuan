//
//  GCCallHistoryTableViewCell.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/5/10.
//

#import "QX9_GCCallHistoryTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMessageContent.h>

@interface QX9_GCCallHistoryTableViewCell_MY7()
/* 头像 */
@property(nonatomic,strong)UIImageView *headerImg;
/* 昵称 */
@property(nonatomic,strong)UILabel *nicknameLab;
/* 通话类型 */
@property(nonatomic,strong)UIImageView *callIconImg;
/* 描述 */
@property(nonatomic,strong)UILabel *descLab;
/* 通话时间 */
@property(nonatomic,strong)UILabel *timeLab;
@end

@implementation QX9_GCCallHistoryTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
-(void)setMsgModel:(GCMessage *)msgModel{
    _msgModel = msgModel;
    
    GCRtcMessageContent *content = msgModel.content;
    // 头像 和 昵称
    [self addObserverWithModel:msgModel.remoteUser];
    // 通话类型
    if ([content isCallSuccess]) {
        // 是否是自己发起的通话
        if ([content isCaller]) {
            self.callIconImg.image = [GCIMModuleService imageNamed:@"im_call_out"];
        }
        else{
            self.callIconImg.image = [GCIMModuleService imageNamed:@"im_call_inner"];
        }
    }
    else{
        // 是否是自己发起的通话
        if ([content isCaller]) {
            self.callIconImg.image = [GCIMModuleService imageNamed:@"im_call_out"];
        }
        else{
            self.callIconImg.image = [GCIMModuleService imageNamed:@"im_call_fail"];
        }
        
    }
    // 描述
    self.descLab.text = [content displayConversationContent];
    // 通话失败，且不是自己拨打
    if (![content isCallSuccess] && ![content isCaller]) {
        self.descLab.textColor = GCColor_Main;
    }
    else{
        self.descLab.textColor = GCColor_Text4;
    }
    // 消息时间
    self.timeLab.text = [NSDate stringFromTimeInterval:msgModel.timestamp dateFormat:(GCDateFormatConversation)];
}

- (void)addObserverWithModel:(GCUserModel *)model {
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar];
    self.nicknameLab.text = model.disPlayName;

     WeakSelf(self);
    // 头像
    [self.KVOController unobserveAll];
    [self.KVOController observe:model keyPaths:@[@"avatar",@"nickname"] options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCUserModel *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        StrongSelf(self);
        // 头像
        [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar];
        // 昵称
        self.nicknameLab.text = model.disPlayName;
    }];
}


#pragma mark - UI

-(void)configSubview{
    self.backgroundColor = UIColor.clearColor;
    self.contentView.backgroundColor = [UIColor clearColor];
    // 长按事件
    UILongPressGestureRecognizer *longGesture = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
    [self.contentView addGestureRecognizer:longGesture];
    // 头像
    [self.contentView addSubview:self.headerImg];
    [self.headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(50, 50));
        make.left.mas_equalTo(16);
        make.centerY.offset(0);
    }];
    // 昵称
    [self.contentView addSubview:self.nicknameLab];
    [self.nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerImg.mas_right).mas_offset(12);
        make.top.mas_equalTo(12);
        make.height.mas_equalTo(22);
    }];
    // 通话类型
    [self.contentView addSubview:self.callIconImg];
    [self.callIconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(20, 20));
        make.centerY.equalTo(self.nicknameLab.mas_centerY);
        make.left.equalTo(self.nicknameLab.mas_right).mas_offset(4);
    }];
    // 描述
    [self.contentView addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nicknameLab.mas_left);
        make.bottom.mas_equalTo(-8);
        make.height.mas_equalTo(18);
    }];
    // 时间
    [self.contentView addSubview:self.timeLab];
    [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.offset(0);
        make.height.mas_equalTo(14);
    }];
    
}

#pragma mark - lazy
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_headerImg, 8);
    }
    return _headerImg;
}
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(14);
    }
    return _nicknameLab;
}
-(UIImageView *)callIconImg{
    if (!_callIconImg) {
        _callIconImg = [UIImageView new];
        _callIconImg.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _callIconImg;
}
-(UILabel *)descLab{
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text4;// GCColor_Main
        _descLab.font = GCFont_Regular(12);
    }
    return _descLab;
}
-(UILabel *)timeLab{
    if (!_timeLab) {
        _timeLab = [UILabel new];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_Regular(11);
        _timeLab.textAlignment = 2;
    }
    return _timeLab;
}
#pragma mark - action
/// 长按事件
- (void)longPressAction:(UILongPressGestureRecognizer *)sender {
    if (sender.state == UIGestureRecognizerStateBegan) {
        self.contentView.backgroundColor = [UIColor colorWithHexString:@"#DBDBDD"];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.contentView.backgroundColor = UIColor.clearColor;
        });
        if ([self.delegate respondsToSelector:@selector(cell_longPressWithModel:)]) {
            [self.delegate cell_longPressWithModel:self.msgModel];
        }
    }
}
@end
