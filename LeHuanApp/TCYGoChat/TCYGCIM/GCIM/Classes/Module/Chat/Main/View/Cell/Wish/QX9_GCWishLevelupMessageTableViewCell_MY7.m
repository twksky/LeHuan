//
//  QX9_GCWishLevelupMessageTableViewCell_MY7.m
//  AFBrowser
//
//  Created by twksky on 2025/11/7.
//

#import "QX9_GCWishLevelupMessageTableViewCell_MY7.h"

@interface QX9_GCWishLevelupMessageTableViewCell_MY7 ()

/** 消息内容容器（聊天气泡） */
@property (nonatomic, strong) UIView *boxView;

/** 背景图片视图 */
@property (nonatomic, strong) UIImageView *backgroundImageView;

/** 左上角图标 */
@property (nonatomic, strong) UIImageView *headerIconView;

/** 第一行文字（title） */
@property (nonatomic, strong) UILabel *titleLabel;

/** 第二行文字（content） */
@property (nonatomic, strong) UILabel *contentLabel;

@end


@implementation QX9_GCWishLevelupMessageTableViewCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupUI];
    }
    return self;
}

#pragma mark - UI布局
- (void)setupUI {
    // 创建消息内容容器（聊天气泡）
    _boxView = [[UIView alloc] init];
    _boxView.layer.cornerRadius = 8;
    _boxView.clipsToBounds = YES;
    [self.contentView addSubview:_boxView];
    
    // 创建背景图片视图（拉伸适配）
    _backgroundImageView = [[UIImageView alloc] init];
    UIImage *bgImage = [GCIMModuleService imageNamed:@"im_chat_wish_levevup_bg"];
    if (bgImage) {
        // 设置图片拉伸模式：上下左右中间拉伸
        bgImage = [bgImage resizableImageWithCapInsets:UIEdgeInsetsMake(bgImage.size.height/2, bgImage.size.width/2, bgImage.size.height/2, bgImage.size.width/2) resizingMode:UIImageResizingModeStretch];
        _backgroundImageView.image = bgImage;
    }
    _backgroundImageView.contentMode = UIViewContentModeScaleToFill;
    [_boxView addSubview:_backgroundImageView];
    [_backgroundImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(_boxView);
    }];
    
    // 左上角图标
    _headerIconView = [[UIImageView alloc] init];
    _headerIconView.image = [GCIMModuleService imageNamed:@"im_chat_wish_heart_levevup"];
    _headerIconView.contentMode = UIViewContentModeScaleAspectFit;
    [_boxView addSubview:_headerIconView];
    
    // 第一行文字（title）
    _titleLabel = [[UILabel alloc] init];
    _titleLabel.textColor = [UIColor colorWithRed:0.96 green:0.88 blue:0.73 alpha:1.0]; // #F5E1BA
    _titleLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    _titleLabel.numberOfLines = 1;
    [_boxView addSubview:_titleLabel];
    
    // 第二行文字（content）
    _contentLabel = [[UILabel alloc] init];
    _contentLabel.textColor = [UIColor whiteColor];
    _contentLabel.font = [UIFont systemFontOfSize:11 weight:UIFontWeightMedium];
    _contentLabel.numberOfLines = 0; // 可以换行
    _contentLabel.textAlignment = NSTextAlignmentLeft; // 左对齐
    [_boxView addSubview:_contentLabel];
    
    // 布局约束
    [self setupConstraints];
    
    // 添加点击手势
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(boxViewTapped:)];
    [_boxView addGestureRecognizer:tapGesture];
    _boxView.userInteractionEnabled = YES;
}

- (void)setupConstraints {
    // 左上角图标
    [_headerIconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_boxView).offset(24);
        make.top.equalTo(_boxView).offset(6);
        make.width.height.mas_equalTo(20);
    }];
    
    // 第一行文字（title）
    [_titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_headerIconView.mas_right).offset(8);
        make.centerY.equalTo(_headerIconView);
        make.right.equalTo(_boxView).offset(-24);
    }];
    
    // 第二行文字（content）
    [_contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_boxView).offset(24);
        make.right.equalTo(_boxView).offset(-24);
        make.top.equalTo(_headerIconView.mas_bottom).offset(12);
        make.bottom.lessThanOrEqualTo(_boxView).offset(-16);
    }];
}

#pragma mark - 手势处理
- (void)boxViewTapped:(UITapGestureRecognizer *)gesture {
    if ([self.delegate respondsToSelector:@selector(didSelectedBoxViewOnMessageCell:)]) {
        [self.delegate didSelectedBoxViewOnMessageCell:self];
    }
}

#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    // 整个高度为98（包括上下为5的间距），所以实际内容高度是88
    CGFloat box_H = 88;
    CGFloat top = data.showCellTime ? (GCMessageStyle.time_H + GCMessageStyle.cell_space_H) : 5;
    
    // 布局boxView（居中显示）
    [_boxView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(top);
        make.centerX.offset(0);
        if (data.style.box_W > 0) {
            make.width.offset(data.style.box_W);
        } else {
            make.width.mas_equalTo(340); // 根据UI图，宽度约340pt
        }
        make.height.offset(box_H);
    }];
    
    // 解析payload获取title和content
    if ([data.content isKindOfClass:GCWishMessageContent.class]) {
        GCWishMessageContent *wishContent = (GCWishMessageContent *)data.content;
        if (wishContent.payload && [wishContent.payload isKindOfClass:[NSString class]]) {
            NSError *err = nil;
            NSData *payloadData = [wishContent.payload dataUsingEncoding:NSUTF8StringEncoding];
            NSDictionary *payloadDic = [NSJSONSerialization JSONObjectWithData:payloadData options:NSJSONReadingMutableContainers error:&err];
            
            if (payloadDic && [payloadDic isKindOfClass:[NSDictionary class]]) {
                NSString *title = payloadDic[@"title"];
                NSString *content = payloadDic[@"content"];
                
                if (title && [title isKindOfClass:[NSString class]]) {
                    _titleLabel.text = title;
                }
                
                if (content && [content isKindOfClass:[NSString class]]) {
                    _contentLabel.text = content;
                }
            }
        }
    }
}

@end

