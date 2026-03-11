//
//  QX9_GCWishMessageTableViewCell_MY7.m
//  AFBrowser
//
//  Created by twksky on 2025/11/7.
//

#import "QX9_GCWishMessageTableViewCell_MY7.h"

@interface QX9_GCWishMessageTableViewCell_MY7 ()

/** 消息内容容器（聊天气泡） */
@property (nonatomic, strong) UIView *boxView;

/** 你收到一个心愿单 */
@property (nonatomic, strong) UILabel           *label1;

/** 心愿礼物：可爱喵杯（888金币）*/
@property (nonatomic, strong) UILabel           *label2;

/** 答谢内容：发一张生活照 */
@property (nonatomic, strong) UILabel           *label3;

/** 失效时间：2025/11/05 */
@property (nonatomic, strong) UILabel           *label4;

/** 点击详情，去完成心愿单，查看惊喜，增加亲密度吧～ */
@property (nonatomic, strong) UILabel           *label5;

/** 查看详情 */
@property (nonatomic, strong) UIButton *btn;

/** 礼物图片 */
@property (nonatomic, strong) UIImageView *giftImageView;

/** 顶部图标（带红色心形） */
@property (nonatomic, strong) UIImageView *headerIconView;

/** 中间内容区域的容器视图 */
@property (nonatomic, strong) UIView *contentContainerView;

/** 背景图片视图 */
@property (nonatomic, strong) UIImageView *backgroundImageView;

@end


@implementation QX9_GCWishMessageTableViewCell_MY7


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
    UIImage *bgImage = [GCIMModuleService imageNamed:@"im_chat_wish_bg"];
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
    
    // 顶部图标（红色心形）
    _headerIconView = [[UIImageView alloc] init];
    _headerIconView.image = [GCIMModuleService imageNamed:@"im_chat_wish_heart"];
    _headerIconView.contentMode = UIViewContentModeScaleAspectFit;
    [_boxView addSubview:_headerIconView];
    
    // 顶部文字 "你收到一个心愿单"
    _label1 = [[UILabel alloc] init];
    _label1.text = @"你收到一个心愿单";
    _label1.textColor = [UIColor whiteColor];
    _label1.font = [UIFont systemFontOfSize:11];
    [_boxView addSubview:_label1];
    
    // 中间内容容器
    _contentContainerView = [[UIView alloc] init];
    _contentContainerView.backgroundColor = [UIColor clearColor];
    _contentContainerView.layer.cornerRadius = 6;
    [_boxView addSubview:_contentContainerView];
    
    // 礼物图片（左侧）
    _giftImageView = [[UIImageView alloc] init];
    _giftImageView.backgroundColor = [UIColor clearColor];
    _giftImageView.layer.cornerRadius = 6;
    _giftImageView.clipsToBounds = YES;
    _giftImageView.contentMode = UIViewContentModeScaleAspectFill;
    [_contentContainerView addSubview:_giftImageView];
    
    // 右侧文字容器
    UIView *textContainerView = [[UIView alloc] init];
    textContainerView.backgroundColor = [UIColor clearColor];
    [_contentContainerView addSubview:textContainerView];
    
    // 心愿礼物文字
    _label2 = [[UILabel alloc] init];
    _label2.text = @"心愿礼物:可爱喵杯(888金币)";
    _label2.textColor = [UIColor whiteColor];
    _label2.font = [UIFont systemFontOfSize:11];
    _label2.numberOfLines = 1;
    [textContainerView addSubview:_label2];
    
    // 答谢内容文字
    _label3 = [[UILabel alloc] init];
    _label3.text = @"答谢内容:发一张生活照";
    _label3.textColor = [UIColor colorWithRed:0.96 green:0.88 blue:0.73 alpha:1.0]; // #F5E1BA
    _label3.font = [UIFont systemFontOfSize:11];
    _label3.numberOfLines = 1;
    [textContainerView addSubview:_label3];
    
    // 失效时间文字
    _label4 = [[UILabel alloc] init];
    _label4.text = @"失效时间:2025/11/05";
    _label4.textColor = [UIColor whiteColor];
    _label4.font = [UIFont systemFontOfSize:10];
    _label4.numberOfLines = 2;
    [textContainerView addSubview:_label4];
    
    // 查看详情按钮
    _btn = [UIButton buttonWithType:UIButtonTypeCustom];
    [_btn setTitle:@"查看详情" forState:UIControlStateNormal];
    [_btn setTitleColor:[UIColor colorWithRed:0.478 green:0.251 blue:0.118 alpha:1.0] forState:UIControlStateNormal]; // #7A401E
    _btn.backgroundColor = [UIColor colorWithRed:1.0 green:0.95 blue:0.7 alpha:1.0]; // 浅黄色
    _btn.layer.cornerRadius = 12;
    _btn.titleLabel.font = [UIFont boldSystemFontOfSize:10];
    [_btn addTarget:self action:@selector(detailButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [textContainerView addSubview:_btn];
    
    // 底部提示文字
    _label5 = [[UILabel alloc] init];
    _label5.text = @"点击详情,去完成心愿单,查看惊喜,增加亲密度吧~";
    _label5.textColor = [UIColor colorWithRed:0.60 green:1.0 blue:0.56 alpha:1.0]; // #98FF90
    _label5.font = [UIFont systemFontOfSize:8];
    _label5.numberOfLines = 1;
    [_boxView addSubview:_label5];
    
    // 布局约束
    [self setupConstraints];
    
    // 添加banner点击手势
    UITapGestureRecognizer *bannerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bannerTapped)];
    [self addGestureRecognizer:bannerTap];
}

- (void)setupConstraints {
    // 顶部图标
    [_headerIconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_boxView).offset(24);
        make.top.equalTo(_boxView).offset(8);
        make.width.height.mas_equalTo(14);
    }];
    
    // 顶部文字
    [_label1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_headerIconView.mas_right).offset(8);
        make.centerY.equalTo(_headerIconView);
        make.right.lessThanOrEqualTo(_boxView).offset(-12);
    }];
    
    // 中间内容容器
    [_contentContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_boxView).offset(12);
        make.right.equalTo(_boxView).offset(-12);
        make.top.equalTo(_headerIconView.mas_bottom).offset(18);
        make.height.mas_equalTo(70);
    }];
    
    // 礼物图片（左侧）
    [_giftImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_contentContainerView).offset(10);
        make.top.equalTo(_contentContainerView).offset(0);
        make.bottom.equalTo(_contentContainerView).offset(-14);
        make.width.equalTo(_giftImageView.mas_height);
    }];
    
    // 右侧文字容器
    UIView *textContainerView = _label2.superview;
    [textContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_giftImageView.mas_right).offset(12);
        make.right.equalTo(_contentContainerView).offset(-4.5);
        make.top.bottom.equalTo(_contentContainerView);
    }];
    
    // 心愿礼物文字
    [_label2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(textContainerView).offset(2);
        make.right.lessThanOrEqualTo(_btn.mas_left).offset(-4.5);
    }];
    
    // 答谢内容文字
    [_label3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_label2);
        make.top.equalTo(_label2.mas_bottom).offset(4);
        make.right.lessThanOrEqualTo(_btn.mas_left).offset(-4.5);
    }];
    
    // 失效时间文字
    [_label4 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_label2);
        make.top.equalTo(_label3.mas_bottom).offset(4);
        make.right.lessThanOrEqualTo(_btn.mas_left).offset(0);
    }];
    
    // 查看详情按钮
    [_btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(textContainerView).offset(-6);
        make.centerY.equalTo(textContainerView).offset(-10);
        make.width.mas_equalTo(60);
        make.height.mas_equalTo(24);
    }];
    
    // 底部提示文字（左边和headerIconView对齐）
    [_label5 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(_headerIconView).offset(3);
        make.right.equalTo(_boxView).offset(-12);
        make.top.equalTo(_contentContainerView.mas_bottom).offset(0);
//        make.bottom.lessThanOrEqualTo(_boxView).offset(-4);
    }];
}


#pragma mark - 按钮点击事件
- (void)detailButtonClicked:(UIButton *)sender {
    // 点击详情按钮的处理，可以通过delegate传递
//    if (<#condition#>) {
//        <#statements#>
//    }
    if ([self.delegate respondsToSelector:@selector(didSelectedBoxViewOnMessageCell:)]) {
        [self.delegate didSelectedBoxViewOnMessageCell:self];
    }
}

- (void)bannerTapped {
    // banner点击事件，可以在这里添加回调
    if ([self.delegate respondsToSelector:@selector(didSelectedCell:)]) {
        [self.delegate didSelectedCell:self];
    }
}

#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    
    // 计算boxView的位置和大小
    CGFloat box_H = data.style.cell_H - (data.showCellTime ? (GCMessageStyle.time_H + GCMessageStyle.cell_space_H * 2) : GCMessageStyle.cell_space_H);
    CGFloat top = data.showCellTime ? (GCMessageStyle.time_H + GCMessageStyle.cell_space_H) : 0;
    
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
    
    // 这里的数据填充由用户自己完成
    // 示例：
    if ([data.content isKindOfClass:GCWishMessageContent.class]) {
        GCWishMessageContent *c = data.content;
        if (c.tipsArray.count == 4) {
            NSArray *a1 = c.tipsArray[0];
            NSArray *a2 = c.tipsArray[1];
            NSArray *a3 = c.tipsArray[2];
            NSArray *a4 = c.tipsArray[3];
            _label1.text = a1[0][@"text"];
            _label2.text = a2[0][@"text"];
            _label3.text = a3[0][@"text"];
            _label4.text = a4[0][@"text"];
        }
//        NSDictionary *dic = [c.payload yy_modelToJSONObject];
        NSError *err = nil;
        NSData *data = [c.payload dataUsingEncoding:NSUTF8StringEncoding];
        NSDictionary *dataDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableContainers error:&err];
//        NSDictionary *dic = c.payload;
        NSString *url = dataDic[@"url"];
        [self.giftImageView sd_setImageWithURL:[NSURL URLWithString:url] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            
        }];

        [_btn setTitle:dataDic[@"button"] forState:UIControlStateNormal];
        
    }
    
    GCWishMessageContent *ccc = data.content;
    NSDictionary *dic = @{};
    if ([ccc.payload isKindOfClass:NSString.class]) {
        dic = [NSDictionary dictionaryWithJson:ccc.payload deleteSpecialChar:NO];
    }
    [_btn setTitle:dic[@"button"] forState:UIControlStateNormal];
//    if ([dic[@"status"] intValue] == 2) {
        [_btn setTitleColor:[UIColor colorWithRed:0.478 green:0.251 blue:0.118 alpha:1.0] forState:UIControlStateNormal]; // #7A401E
        _btn.backgroundColor = [UIColor colorWithRed:1.0 green:0.95 blue:0.7 alpha:1.0]; // 浅黄色
//    }else{
//        [_btn setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal]; // #7A401E
//        _btn.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
//    }
     
}

@end
