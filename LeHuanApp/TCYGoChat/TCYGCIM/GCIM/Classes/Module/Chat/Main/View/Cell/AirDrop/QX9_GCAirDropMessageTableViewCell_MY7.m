//
//  GCAirDropMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/3/23.
//

#import "QX9_GCAirDropMessageTableViewCell_MY7.h"
#import <GCPublic/MWDataSync+Extension.h>

@interface QX9_GCAirDropMessageTableViewCell_MY7 ()

/** 标题 */
@property (nonatomic, strong) UILabel           *titleLb;

/** 按钮 */
@property (nonatomic, strong) UILabel           *statusLb;

@end


@implementation QX9_GCAirDropMessageTableViewCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {

        // 标题
        _titleLb = [[[UILabel.new makeFont:GCFont_Regular(14)] makeTextColor:UIColor.whiteColor] makeText:@"我召唤了空投"];
        [self.boxView addSubview:_titleLb];
        
        // 状态
        _statusLb = [UILabel.new makeFont:GCFont_Regular(11)];
        [self.boxView addSubview:_statusLb];
        
        //布局
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(14);
            make.top.offset(10);
            make.right.offset(-14);
        }];
    }
    return self;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    // 气泡装扮
    self.bubbleIconView.image = [GCIMModuleService imageNamed:@"im_chat_messageBubble_icon_airDrop"];

    // 更新状态
    [self updateStatus];
    
    // 监听
    [self addObserves];
    
    // 更新布局
    if (data.isSender) {
        _titleLb.textAlignment = NSTextAlignmentRight;
        [_statusLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.right.equalTo(self.titleLb);
            make.bottom.offset(-10);
        }];
        [self.bubbleIconView mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.width.offset(55);
            make.height.offset(40);
            make.bottom.equalTo(self.boxView.mas_bottom).offset(6);
            make.left.equalTo(self.boxView).offset(-11);
        }];
    } else {
        _titleLb.textAlignment = NSTextAlignmentLeft;
        [_statusLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.titleLb);
            make.bottom.offset(-10);
        }];
        [self.bubbleIconView mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.width.offset(55);
            make.height.offset(40);
            make.bottom.equalTo(self.boxView.mas_bottom).offset(6);
            make.right.equalTo(self.boxView.mas_right).offset(12);
        }];
    }
}

/// 更新状态
- (void)updateStatus {
    GCAirDropMessageContent *content = self.data.content;
    switch (content.status) {
            // 已领取
        case GCAirDropStatusReceived: {
            UIImage *image = [GCModuleService imageNamed:@"icon_arrow_right_white7_12"];
            NSTextAttachment *attachment = NSTextAttachment.new;
            attachment.image = image;
            attachment.bounds = CGRectMake(0, -2, 12, 12);
            NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[[NSAttributedString alloc] initWithString:@"已领取" attributes:@{NSForegroundColorAttributeName : [UIColor.whiteColor colorWithAlphaComponent:0.7]}]];
            [attributeString appendAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
            self.statusLb.attributedText = attributeString;
        }
            break;
            // 已抢光
        case GCAirDropStatusDone: {
            UIImage *image = [GCModuleService imageNamed:@"icon_arrow_right_white7_12"];
            NSTextAttachment *attachment = NSTextAttachment.new;
            attachment.image = image;
            attachment.bounds = CGRectMake(0, -2, 12, 12);
            NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[[NSAttributedString alloc] initWithString:@"已抢光" attributes:@{NSForegroundColorAttributeName : [UIColor.whiteColor colorWithAlphaComponent:0.7]}]];
            [attributeString appendAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
            self.statusLb.attributedText = attributeString;
        }
            break;
            // 已过期
        case GCAirDropStatusExpired: {
            UIImage *image = [GCModuleService imageNamed:@"icon_arrow_right_white7_12"];
            NSTextAttachment *attachment = NSTextAttachment.new;
            attachment.image = image;
            attachment.bounds = CGRectMake(0, -2, 12, 12);
            NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[[NSAttributedString alloc] initWithString:@"已过期" attributes:@{NSForegroundColorAttributeName : [UIColor.whiteColor colorWithAlphaComponent:0.7]}]];
            [attributeString appendAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
            self.statusLb.attributedText = attributeString;
        }
            break;
            // 未领取
        default: {
            UIImage *image = [GCModuleService imageNamed:@"icon_arrow_right_yellow_12"];
            NSTextAttachment *attachment = NSTextAttachment.new;
            attachment.image = image;
            attachment.bounds = CGRectMake(0, -2, 12, 12);
            NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[[NSAttributedString alloc] initWithString:@"点击领取" attributes:@{NSForegroundColorAttributeName : GCColor_Yellow}]];
            [attributeString appendAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
            self.statusLb.attributedText = attributeString;
        }
            break;
    }
}


#pragma mark - 添加观察者
- (void)addObserves {
    [super addObserves];
    GCAirDropMessageContent *content = self.data.content;
    __weak typeof(self) weakSelf = self;
    [MWDataSync removeSyncObject:content];
    [MWDataSync addObserver:self object:content syncBlock:^(id object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        [weakSelf updateStatus];
    }];
}


@end
