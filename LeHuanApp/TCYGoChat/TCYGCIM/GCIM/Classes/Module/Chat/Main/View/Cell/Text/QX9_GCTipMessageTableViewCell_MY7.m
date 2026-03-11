//
//  GCTipMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCTipMessageTableViewCell_MY7.h"

@implementation QX9_GCTipMessageTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
                
        //容器
        _boxView = UIView.new;
        _boxView.backgroundColor = [GCColor_Text1 colorWithAlphaComponent:0.3];
        [_boxView roundCornerRadius:6 borderWidth:0 borderColor:nil];
        [self.contentView addSubview:_boxView];

        // 提示文本
        _textLb = [YYLabel new];
        _textLb.frame = CGRectMake(0, 32, UIScreen.mainScreen.bounds.size.width, 16);
        _textLb.textVerticalAlignment = YYTextVerticalAlignmentTop;
        _textLb.textAlignment = NSTextAlignmentLeft;
        _textLb.numberOfLines = 0;
        _textLb.textColor = UIColor.whiteColor;
        _textLb.font = GCFont_Regular(14);
        [_boxView addSubview:_textLb];
        [_textLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(10);
            make.bottom.offset(-10);
            make.left.offset(12);
            make.right.offset(-12);
        }];
    }
    return self;
}

/// 图片
- (UIImageView *)imgView {
    if (!_imgView) {
        _imgView = UIImageView.new;
        [_boxView addSubview:_imgView];
    }
    return _imgView;
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath { 
    [super attachData:data atIndexPath:indexPath];
    
    CGFloat box_H = data.style.cell_H - (data.showCellTime ? (GCMessageStyle.time_H + GCMessageStyle.cell_space_H*2) : GCMessageStyle.cell_space_H);
    CGFloat top = data.showCellTime ? GCMessageStyle.time_H + GCMessageStyle.cell_space_H : 0;
    
    [_boxView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(top);
        make.centerX.offset(0);
        make.width.offset(data.style.content_W + 24);
        make.height.offset(box_H);
    }];
    
    [self updateContent];
    [self observeContent];
}


#pragma mark - 更新内容
- (void)updateContent {
    GCSystemMessageContent *content = self.data.content;
    if (content.attributeText.length) {
        self.textLb.text = nil;
        self.textLb.attributedText = content.attributeText;
        __weak typeof(self) weakSelf = self;
        content.tapLinkTypeAction = ^(GCServiceTipMessageModel *model) {
            if ([weakSelf.delegate respondsToSelector:@selector(messageCell:tapActionAtServiceTipsModel:)]) {
                [weakSelf.delegate messageCell:weakSelf tapActionAtServiceTipsModel:model];
            }
        };
    } else {
        self.textLb.attributedText = nil;
        self.textLb.textColor = UIColor.whiteColor;
        self.textLb.font = GCFont_Regular(14);
        self.textLb.text = content.text;
    }
}


#pragma mark - 监听
- (void)observeContent {
    [self.KVOController unobserveAll];
    GCRecallMessageContent *content = self.data.content;
    if ([content isKindOfClass:GCRecallMessageContent.class]) {
        if (content.editEnable) {
            WeakSelf(self);
            [self.KVOController observe:content keyPath:@"editEnable" options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRecallMessageContent *object, NSDictionary<NSString *,id> * _Nonnull change) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!object.editEnable) {
                        // 更新内容，删除重新编辑
                        content.attributeText = nil;
                        [weakself updateContent];
                    }
                });
            }];
        }
    }
}


@end
 
