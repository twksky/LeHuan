//
//  GCConversationOtherCell.m
//  GCIM
//
//  Created by 轻风 on 2022/1/17.
//
//  消息-聊天列表 家族/广场cell (与普通用户聊天cell区分)

#import "QX9_GCConversationOtherCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCConversation.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCModuleService.h>
#import "GCYtdIncomeItem.h"
#import "AttributedStringCommon.h"


@interface QX9_GCConversationOtherCell_MY7 ()

@property (nonatomic, strong) UIImageView *headImgV;
@property (nonatomic, strong) UILabel *nameLab;
@property (nonatomic, strong) UILabel *detailLab;
@property (nonatomic, strong) UIButton *badgeBtn;///<角标

/** GCConversation */
@property (nonatomic, strong) GCConversation            *conversation;

@property (nonatomic, strong) UILabel *timeLab;///<时间
@end

@implementation QX9_GCConversationOtherCell_MY7

- (void)dealloc
{
    [self.KVOController unobserveAll];
}

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self setUI];
        
    }
    return self;
}

- (void)setUI {

    [self.contentView addSubview:self.headImgV];
    [self.headImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.centerY.mas_equalTo(0);
        make.width.height.mas_equalTo(50);
    }];
    
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headImgV.mas_right).offset(12);
        make.top.mas_equalTo(12);
        make.height.mas_equalTo(22);
    }];
    
    [self.contentView addSubview:self.detailLab];
    
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headImgV.mas_right).offset(12);
        make.top.mas_equalTo(12);
        make.height.mas_equalTo(22);
    }];
    
    [self.detailLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headImgV.mas_right).offset(12);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-12);
    }];
    
    self.badgeBtn.hidden = YES;
    
    [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.contentView.mas_right).offset(-16);
        make.left.greaterThanOrEqualTo(self.detailLab.mas_right).offset(5);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-12);
    }];
    [self.timeLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.timeLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    
}


#pragma mark - Getter

- (UIImageView *)headImgV
{
    if(!_headImgV){
        _headImgV = UIImageView.new;
        
    }
    return _headImgV;
}

- (UILabel *)nameLab
{
    if(!_nameLab){
        _nameLab = UILabel.new;
        _nameLab.font = GCFont_Regular(14);
        _nameLab.textColor = GCColor_Text1;
    }
    return _nameLab;
}

- (UILabel *)detailLab
{
    if(!_detailLab){
        _detailLab = UILabel.new;
        _detailLab.font = GCFont_Regular(12);
        _detailLab.textColor = GCColor_Text4;
    }
    return _detailLab;
}

- (UIButton *)badgeBtn {
    if (!_badgeBtn) {
        
        
        _badgeBtn = [UIButton new];
        _badgeBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 5);
        [_badgeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _badgeBtn.backgroundColor = GCColor_Red;
        _badgeBtn.titleLabel.font = GCFont_GilroyMedium(9);
        _badgeBtn.hidden = YES;
        _badgeBtn.layer.cornerRadius = 8;
        _badgeBtn.layer.borderColor = UIColor.whiteColor.CGColor;
        _badgeBtn.layer.borderWidth = 2;
        _badgeBtn.layer.masksToBounds = true;
        [self.contentView addSubview:_badgeBtn];
        
        [_badgeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.headImgV.mas_top);
            make.centerX.equalTo(self.headImgV.mas_right);
            make.height.mas_equalTo(16);
            make.width.mas_greaterThanOrEqualTo(16);
        }];
    }
    return _badgeBtn;
}

- (UILabel *)timeLab {
    if (!_timeLab) {
        _timeLab = [UILabel new];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_Regular(11);
        _timeLab.textAlignment = NSTextAlignmentRight;
        [self.contentView addSubview:_timeLab];
    }
    return _timeLab;
}


#pragma mark - 绑定数据
- (void)attachData:(GCConversation *)conversation {
    
    self.conversation = conversation;
    switch (conversation.conversationId) {
            // 未回复消息
        case GCConversationId_NoReplyMessageId: {
           
            _headImgV.image = [GCIMModuleService imageNamed:@"conversion_no_reply"];
            _nameLab.text = @"未回复消息";
            
        }
            break;
            
        case GCConversationId_YstIncomeId:{
            _headImgV.image = [GCIMModuleService imageNamed:@"conversion_yst"];
            GCYtdIncomeItem *item = (GCYtdIncomeItem *)conversation.attachData;
            
            _nameLab.text = item.title;
            _nameLab.text = @"昨日收益";
            
            
        }
            break;
            
        default:{
            _nameLab.text = @"";
            _detailLab.text = @"";
            _headImgV.hidden = YES;
        }
            break;
    }
    // 更新角标
    [self updateBadge];
    
    
    [self updateMessageText];
    [self updateTime];
    
    [self addKVO];
}


- (void)updateBadge
{
    self.badgeBtn.hidden = !(self.conversation.unreadMessagesCount >0);
    NSString *badgeStr = self.conversation.unreadMessagesCount > 99 ? @"99+" : @(self.conversation.unreadMessagesCount).stringValue;
    [self.badgeBtn setTitle:badgeStr forState:UIControlStateNormal];
}

- (void)updateMessageText
{
    if(self.conversation.conversationId == GCConversationId_NoReplyMessageId){
        self.detailLab.attributedText = self.conversation.displayAttributeText;
    }else if(self.conversation.conversationId == GCConversationId_YstIncomeId){
        GCYtdIncomeItem *item = (GCYtdIncomeItem *)self.conversation.attachData;
        NSMutableAttributedString *as = [AttributedStringCommon textAttributedString:@"昨日总收益" font:GCFont_Regular(12) textColor:GCColor_Text4 scale:NO];
        NSString *icome = [NSString stringWithFormat:@"%.2f元",item.income];
        NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:icome font:GCFont_Regular(12) textColor:GCColor_Red scale:NO];
        [as appendAttributedString:as2];
        self.detailLab.attributedText =as;
    }
   
}




/// 更新时间
- (void)updateTime {
    
    if(self.conversation.conversationId == GCConversationId_NoReplyMessageId){
        self.timeLab.text = self.conversation.timestamp > 0 ? [NSDate stringFromTimeInterval:self.conversation.timestamp dateFormat:GCDateFormatConversation] : @"";
    }else if(self.conversation.conversationId == GCConversationId_YstIncomeId){
        self.timeLab.text = @"";
    }
   
}

- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    // 监听未读数
    [self.KVOController observe:self.conversation keyPath:MWProperty(self.conversation, unreadMessagesCount) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWSafePerformOnMainThead(^{
            [weakSelf updateBadge];
        });
    }];
}

@end
