//
//  GCShitiGiftCell.m
//  GCGift
//
//  Created by twksky on 2025/11/10.
//

#import "GCShitiGiftCell.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import <AFBrowser/AFPlayerView.h>
#import "AFBrowserItem.h"
#import "AFBrowserConfiguration.h"
#import "AFBrowserViewController.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import "GCshitiCodeView.h"
#import "QX9_GCDataUtils_MY7.h"

@interface GCShitiGiftCell ()<AFBrowserDelegate>

/// 背景图片视图
@property (nonatomic, strong) UIImageView *backgroundImageView;
/// giftIdLabel 的背景视图
@property (nonatomic, strong) UIView *giftIdLabelBackgroundView;

/// 礼品图片视图
@property (nonatomic, strong) UIImageView *giftImageView;

/// ID标签
@property (nonatomic, strong) UILabel *giftIdLabel;

/// 接收者名称标签（我赠送的）
@property (nonatomic, strong) UILabel *recipientNameLabel;

/// 发送者头像（我收到的）
@property (nonatomic, strong) UIImageView *senderAvatarImageView;

/// 发送者名称标签（我收到的）
@property (nonatomic, strong) UILabel *senderNameLabel;

/// 礼品名称和数量标签
@property (nonatomic, strong) UILabel *giftNameLabel;

/// 价格标签
@property (nonatomic, strong) UILabel *priceLabel;

/// 寄语标签
@property (nonatomic, strong) UILabel *messageLabel;
@property (nonatomic, strong) UILabel *messageTLabel;

/// 发送消息按钮（我赠送的）
@property (nonatomic, strong) UIButton *sendMessageButton;

/// 上传返图按钮（我收到的）领取实物
@property (nonatomic, strong) UIButton *btn1_lingqu;

/// 联系客服按钮（我收到的）我要兑换
@property (nonatomic, strong) UIButton *btn2_duihuan;

/// 按钮容器（我收到的）
@property (nonatomic, strong) UIView *buttonContainerView;

/// 查看实物券码按钮
@property (nonatomic, strong) UIButton *viewCouponCodeButton;

/// Cell类型
@property (nonatomic, assign) GCShitiGiftCellType cellType;

@property (nonatomic, strong) UIImageView *photoBackImageView;
@property (nonatomic, strong) UIImageView *photoBacktag;

@end

@implementation GCShitiGiftCell

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.backgroundColor = [UIColor clearColor];
        [self setupSubviews];
    }
    return self;
}

- (void)setupSubviews {
    // 背景图片
    self.backgroundImageView = [[UIImageView alloc] init];
    self.backgroundImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_cell"];
    self.backgroundImageView.contentMode = UIViewContentModeScaleToFill;
    [self.contentView addSubview:self.backgroundImageView];
    
    [self.backgroundImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView).insets(UIEdgeInsetsMake(0, 16, 12, 16));
    }];
    
    // 礼品图片
    self.giftImageView = [[UIImageView alloc] init];
    self.giftImageView.contentMode = UIViewContentModeScaleAspectFit;
    self.giftImageView.clipsToBounds = YES;
    [self.contentView addSubview:self.giftImageView];
    
    [self.giftImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(36);
        make.top.equalTo(self.contentView).offset(36+8+5);
        make.width.mas_equalTo(70);
        make.height.mas_equalTo(70);
    }];
    
    // ID标签
    self.giftIdLabel = [[UILabel alloc] init];
    self.giftIdLabel.textColor = [UIColor colorWithHexString:@"#272727"];
    self.giftIdLabel.font = GCFont_Bold(10);
    self.giftIdLabel.textAlignment = NSTextAlignmentLeft;
    self.giftIdLabel.backgroundColor = [UIColor clearColor];
    [self.contentView addSubview:self.giftIdLabel];
    
    // ID标签背景视图 - 添加到 label 下面，紧挨着 label
    self.giftIdLabelBackgroundView = [[UIView alloc] init];
    self.giftIdLabelBackgroundView.backgroundColor = [UIColor colorWithHexString:@"#F8DC00"];
    self.giftIdLabelBackgroundView.hidden = YES;
    // 将背景视图插入到 label 下面，确保它在 label 下方且紧挨着
    [self.contentView insertSubview:self.giftIdLabelBackgroundView belowSubview:self.giftIdLabel];
    
    [self.giftIdLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        // 相对于背景图片定位，在左上角，左边8+5=13像素间隙（8像素外间距+5像素内边距），往下移动26像素
        make.left.equalTo(self.backgroundImageView).offset(10); // 8像素外间距 + 5像素内边距
        make.right.lessThanOrEqualTo(self.backgroundImageView).offset(-13); // 右边也要留出内边距
        make.height.mas_equalTo(24);
        make.top.equalTo(self.backgroundImageView).offset(22); // 往下移动26像素
    }];

    // 查看实物券码按钮
    self.viewCouponCodeButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.viewCouponCodeButton setTitle:@"点击查看实物券码" forState:UIControlStateNormal];
    [self.viewCouponCodeButton setTitleColor:[UIColor colorWithHexString:@"#FFFFFF"] forState:UIControlStateNormal];
    self.viewCouponCodeButton.titleLabel.font = GCFont_Medium(10);
    self.viewCouponCodeButton.backgroundColor = [UIColor colorWithHexString:@"#FBB100" alpha:1];
    self.viewCouponCodeButton.layer.cornerRadius = 9.0;
    self.viewCouponCodeButton.clipsToBounds = YES;
    self.viewCouponCodeButton.hidden = YES;
    [self.viewCouponCodeButton addTarget:self action:@selector(viewCouponCodeButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.viewCouponCodeButton];
    
    [self.viewCouponCodeButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.backgroundImageView).offset(30);
        make.right.equalTo(self.backgroundImageView).offset(-16);
        make.width.mas_equalTo(92);
        make.height.mas_equalTo(18);
    }];
    
    // 发送者头像（我收到的）
    self.senderAvatarImageView = [[UIImageView alloc] init];
    self.senderAvatarImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.senderAvatarImageView.clipsToBounds = YES;
    self.senderAvatarImageView.layer.cornerRadius = 8;
    self.senderAvatarImageView.hidden = YES;
    [self.contentView addSubview:self.senderAvatarImageView];
    
    [self.senderAvatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.giftImageView.mas_right).offset(8);
        make.top.equalTo(self.giftImageView.mas_top).offset(4);
        make.width.height.mas_equalTo(40);
    }];
    
    // 接收者名称标签（我赠送的）
    self.recipientNameLabel = [[UILabel alloc] init];
    self.recipientNameLabel.font = GCFont_Medium(14);
    self.recipientNameLabel.textColor = [UIColor blackColor];
    [self.contentView addSubview:self.recipientNameLabel];
    
    [self.recipientNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.giftImageView.mas_right).offset(8);
        make.top.equalTo(self.giftImageView.mas_top).offset(0);
        make.right.lessThanOrEqualTo(self.contentView).offset(-36);
    }];
    
    // 发送者名称标签（我收到的）
    self.senderNameLabel = [[UILabel alloc] init];
    self.senderNameLabel.font = GCFont_Medium(14);
    self.senderNameLabel.textColor = [UIColor blackColor];
    self.senderNameLabel.hidden = YES;
    [self.contentView addSubview:self.senderNameLabel];
    
    [self.senderNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.senderAvatarImageView.mas_right).offset(8);
        make.top.equalTo(self.senderAvatarImageView.mas_top);
        make.right.lessThanOrEqualTo(self.contentView).offset(-36);
    }];
    
    // 礼品名称和数量标签
    self.giftNameLabel = [[UILabel alloc] init];
    self.giftNameLabel.font = GCFont_Medium(14);
    self.giftNameLabel.textColor = [UIColor colorWithHexString:@"#FBB100"];;
    [self.contentView addSubview:self.giftNameLabel];
    
    [self.giftNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.senderNameLabel.mas_left).offset(0);
        make.top.equalTo(self.recipientNameLabel.mas_bottom).offset(2);
        make.right.lessThanOrEqualTo(self.contentView).offset(-36);
    }];
    
    // 价格标签
    self.priceLabel = [[UILabel alloc] init];
    self.priceLabel.font = GCFont_Regular(10);
    self.priceLabel.textColor = [UIColor colorWithHexString:@"#B3B3B3"];;
    [self.contentView addSubview:self.priceLabel];
    
    [self.priceLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.giftNameLabel.mas_right).offset(8);
        make.bottom.equalTo(self.giftNameLabel.mas_bottom);
        make.right.lessThanOrEqualTo(self.contentView).offset(-36);
    }];
    
    // 寄语标签
    self.messageLabel = [[UILabel alloc] init];
    self.messageLabel.font = GCFont_Regular(12);
    self.messageLabel.textColor = [UIColor blackColor];
    self.messageLabel.numberOfLines = 1;
    self.messageLabel.text = @"寄语:";
    [self.contentView addSubview:self.messageLabel];
    
    [self.messageLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.giftImageView.mas_right).offset(8);
        make.top.equalTo(self.giftNameLabel.mas_bottom).offset(6);
//        make.right.equalTo(self.contentView).offset(-36);
        make.width.offset(32);
    }];
    self.messageTLabel = [[UILabel alloc] init];
    self.messageTLabel.font = GCFont_Regular(12);
    self.messageTLabel.textColor = [UIColor colorWithHexString:@"#B3B3B3"];;
    self.messageTLabel.numberOfLines = 2;
    [self.contentView addSubview:self.messageTLabel];
    
    [self.messageTLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.messageLabel.mas_right).offset(0);
        make.top.equalTo(self.messageLabel.mas_top).offset(0);
        make.right.equalTo(self.contentView).offset(-36);
    }];
    
    // 按钮容器（我收到的）
    self.buttonContainerView = [[UIView alloc] init];
    self.buttonContainerView.hidden = YES;
    [self.contentView addSubview:self.buttonContainerView];
    
    [self.buttonContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(36);
        make.right.equalTo(self.contentView).offset(-36);
        make.bottom.equalTo(self.contentView).offset(-15-16);
        make.height.mas_equalTo(34);
    }];
    
    // 上传返图按钮（我收到的）
    self.btn1_lingqu = [UIButton buttonWithType:UIButtonTypeCustom];
    self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
    self.btn1_lingqu.layer.borderColor = [UIColor colorWithRed:1.0 green:0.9 blue:0.7 alpha:1.0].CGColor;
    self.btn1_lingqu.layer.borderWidth = 1.0;
    self.btn1_lingqu.layer.cornerRadius = 17;
    [self.btn1_lingqu setTitle:@"领取实物券" forState:UIControlStateNormal];
    [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.btn1_lingqu.titleLabel.font = GCFont_Medium(12);
    [self.btn1_lingqu addTarget:self action:@selector(btn1_lingquTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.buttonContainerView addSubview:self.btn1_lingqu];
    
    [self.btn1_lingqu mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.equalTo(self.buttonContainerView);
        make.bottom.equalTo(self.buttonContainerView).offset(0);
        make.width.equalTo(self.buttonContainerView).multipliedBy(0.48);
    }];
    
    // 联系客服按钮（我收到的）
    self.btn2_duihuan = [UIButton buttonWithType:UIButtonTypeCustom];
    self.btn2_duihuan.backgroundColor = [UIColor colorWithRed:1.0 green:0.8 blue:0.0 alpha:1.0];
    self.btn2_duihuan.layer.cornerRadius = 17;
    [self.btn2_duihuan setTitle:@"我要兑换" forState:UIControlStateNormal];
    [self.btn2_duihuan setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.btn2_duihuan.titleLabel.font = GCFont_Medium(12);
    [self.btn2_duihuan addTarget:self action:@selector(btn2_duihuanTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.buttonContainerView addSubview:self.btn2_duihuan];
    
    [self.btn2_duihuan mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.equalTo(self.buttonContainerView);
        make.bottom.equalTo(self.buttonContainerView).offset(0);
        make.width.equalTo(self.buttonContainerView).multipliedBy(0.48);
    }];
    
    // 发送消息按钮（我赠送的）
    self.sendMessageButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
    self.sendMessageButton.layer.cornerRadius = 17;
    [self.sendMessageButton setTitle:@"给对方发送消息" forState:UIControlStateNormal];
    [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.sendMessageButton.titleLabel.font = GCFont_Medium(14);
    [self.sendMessageButton addTarget:self action:@selector(sendMessageButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    self.sendMessageButton.hidden = YES;
    [self.contentView addSubview:self.sendMessageButton];
    
    [self.sendMessageButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView).offset(36);
        make.right.equalTo(self.contentView).offset(-36);
        make.bottom.equalTo(self.contentView).offset(-15-15);
        make.height.mas_equalTo(34);
    }];
    
    //photoBack
    self.photoBackImageView = [[UIImageView alloc] init];
    self.photoBackImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.photoBackImageView.clipsToBounds = YES;
    self.photoBackImageView.layer.cornerRadius = 8;
    self.photoBackImageView.hidden = YES;
    self.photoBackImageView.userInteractionEnabled = YES;
    [self.contentView addSubview:self.photoBackImageView];
    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(singleTap:)];
    [self.photoBackImageView addGestureRecognizer:tap1];
    
    [self.photoBackImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-40);
        make.top.equalTo(self.recipientNameLabel.mas_top).offset(0);
        make.width.height.mas_equalTo(40);
    }];
    
    self.photoBacktag = [[UIImageView alloc] init];
    self.photoBacktag.hidden = YES;
    [self.contentView addSubview:self.photoBacktag];
    self.photoBacktag.image = [GCGiftModuleService imageNamed:@"gift_shiti_photoBack"];
    [self.photoBacktag mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-30);
        make.top.equalTo(self.recipientNameLabel.mas_top).offset(-5);
    }];
}

-(void)singleTap:(UITapGestureRecognizer *)tap {
    NSMutableArray *items = [NSMutableArray array];
    [@[self.model.photoBack] enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        AFBrowserItem *item = [AFBrowserItem itemWithImage:obj coverImage:[obj gc_imageUrlWithQuality:20] width:0 height:0 size:0];
        item.userInfo = @"isFromCard";
        [items addObject:item];
    }];
    AFBrowserConfiguration *configuration = AFBrowserConfiguration.new.makeSelectedIndex(0).makeDelegate(self).makePageControlType(AFPageControlTypeText);
    [AFBrowserViewController.new.makeConfiguration(configuration) browse];
}

#pragma mark - AFBrowserDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInBrowser:(AFBrowserViewController *)browser  {
    return @[self.model.photoBack].count;
}

/// 构造item数据源
- (AFBrowserItem *)browser:(AFBrowserViewController *)browser itemForBrowserAtIndex:(NSInteger)index {
    return [AFBrowserItem itemWithImage:self.model.photoBack coverImage:nil width:0 height:0 size:0];
}

/// 返回转场的View
- (UIView *)browser:(AFBrowserViewController *)browser viewForTransitionAtIndex:(NSInteger)index{
    return self.photoBackImageView;
}

- (void)browser:(AFBrowserViewController *)browser longPressActionAtIndex:(NSInteger)cellIndex {
   
}

///// 从当前的消息数据中 取出图片的消息，并构造BrowserItem数据源
//- (NSMutableArray <AFBrowserItem *> *)getBrowserItemsFromMessagesWithIndex:(NSInteger)index {
//
//}

//AFBrowserDelegate 👆

-(void)setModel:(GCShiwuGiftModel *)model{
    NSLog(@"兑换状态-id:%lld,kind:%lld,photoStatus:%lld,status:%lld,remark:%@,",model.rId,model.kind,model.photoStatus,model.status,model.remark);
    _model = model;
    [self configureWithType:self.type giftImageUrl:model.giftUrl giftId:[NSString stringWithFormat:@"ID:%lld",model.rId] giftName:model.giftName quantity:model.num price:model.point message:model.greeting recipientName:model.nickname senderName:model.nickname senderAvatarUrl:model.avatar];
    if (model.photoBack.length>0) {
        self.photoBackImageView.hidden = NO;
        self.photoBacktag.hidden = NO;
        [self.photoBackImageView sd_setImageWithURL:[NSURL URLWithString:[model.photoBack gc_imageUrlWithQuality:40]]
                              placeholderImage:PlaceholderImage_Default];
    }else{
        self.photoBackImageView.hidden = YES;
        self.photoBacktag.hidden = YES;
    }
    // 状态 2:已领取 3:兑换中 4:已兑换
    
    if (MWCache.user.isFemale) {
        //女
        [self.btn1_lingqu setTitle:@"领取实物券" forState:UIControlStateNormal];
        
        if (model.kind == 0) {
            self.btn1_lingqu.enabled = YES;
            self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700" alpha:0.2];
            self.btn1_lingqu.layer.borderColor = [UIColor colorWithHexString:@"#FBE500"].CGColor;
            self.btn1_lingqu.layer.borderWidth = 1.0;
            [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            
            self.btn2_duihuan.enabled = YES;
            self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
            self.btn2_duihuan.layer.borderWidth = 0;
            [self.btn2_duihuan setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        }
        if (model.kind == 1) {
            if (model.photoStatus == 0) {
                self.btn1_lingqu.enabled = YES;
                self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700" alpha:0.2];
                self.btn1_lingqu.layer.borderColor = [UIColor colorWithHexString:@"#FBE500"].CGColor;
                self.btn1_lingqu.layer.borderWidth = 1.0;
                [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                
                self.btn2_duihuan.enabled = NO;
                self.btn2_duihuan.layer.borderWidth = 0;
                self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 1) {
                self.btn1_lingqu.enabled = YES;
                self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700" alpha:0.2];
                self.btn1_lingqu.layer.borderColor = [UIColor colorWithHexString:@"#FBE500"].CGColor;
                self.btn1_lingqu.layer.borderWidth = 1.0;
                [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                
                self.btn2_duihuan.enabled = NO;
                self.btn2_duihuan.layer.borderWidth = 0;
                self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 2) {
                if (model.status == 2) {
                    self.btn1_lingqu.enabled = YES;
                    self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700" alpha:0.2];
                    self.btn1_lingqu.layer.borderColor = [UIColor colorWithHexString:@"#FBE500"].CGColor;
                    self.btn1_lingqu.layer.borderWidth = 1.0;
                    [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                    
                    self.btn2_duihuan.enabled = NO;
                    self.btn2_duihuan.layer.borderWidth = 0;
                    self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                    [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                }
                if (model.status == 3) {
                    self.btn1_lingqu.enabled = YES;
                    self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700" alpha:0.2];
                    self.btn1_lingqu.layer.borderColor = [UIColor colorWithHexString:@"#FBE500"].CGColor;
                    self.btn1_lingqu.layer.borderWidth = 1.0;
                    [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                    
                    self.btn2_duihuan.enabled = NO;
                    self.btn2_duihuan.layer.borderWidth = 0;
                    self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                    [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                }
                if (model.status == 4) {
                    self.btn1_lingqu.enabled = NO;
                    self.btn1_lingqu.layer.borderWidth = 0;
                    [self.btn1_lingqu setTitle:@"礼物领取成功" forState:UIControlStateNormal];
                    self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                    [self.btn1_lingqu setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                    
                    self.btn2_duihuan.enabled = NO;
                    self.btn2_duihuan.layer.borderWidth = 0;
                    self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                    [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                }
            }
            if (model.photoStatus == 3) {
                self.btn1_lingqu.enabled = YES;
                self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#FBE700" alpha:0.2];
                self.btn1_lingqu.layer.borderColor = [UIColor colorWithHexString:@"#FBE500"].CGColor;
                self.btn1_lingqu.layer.borderWidth = 1.0;
                [self.btn1_lingqu setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                
                self.btn2_duihuan.enabled = NO;
                self.btn2_duihuan.layer.borderWidth = 0;
                self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
            }
        }
        if (model.kind == 2) {
            if (model.photoStatus == 1) {
                self.btn1_lingqu.enabled = NO;
                self.btn1_lingqu.layer.borderWidth = 0;
                self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn1_lingqu setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                
                self.btn2_duihuan.enabled = YES;
                self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                self.btn2_duihuan.layer.borderWidth = 0;
                [self.btn2_duihuan setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 2) {
                self.btn1_lingqu.enabled = NO;
                self.btn1_lingqu.layer.borderWidth = 0;
                self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn1_lingqu setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                
                self.btn2_duihuan.enabled = NO;
                self.btn2_duihuan.layer.borderWidth = 0;
                self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn2_duihuan setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 3) {
                self.btn1_lingqu.enabled = NO;
                self.btn1_lingqu.layer.borderWidth = 0;
                self.btn1_lingqu.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                [self.btn1_lingqu setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                
                self.btn2_duihuan.enabled = YES;
                self.btn2_duihuan.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                self.btn2_duihuan.layer.borderWidth = 0;
                [self.btn2_duihuan setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
        }
    }
    
    if(MWCache.user.isMale && (self.cellType == GCShitiGiftCellTypeReceived)){
        //男接受
        if (model.kind == 1) {
            if (model.photoStatus == 0) {
                self.sendMessageButton.enabled = YES;
                self.sendMessageButton.layer.borderWidth = 0;
                self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 1) {
                self.sendMessageButton.enabled = YES;
                self.sendMessageButton.layer.borderWidth = 0;
                self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 2) {
                if (model.status == 2) {
                    self.sendMessageButton.enabled = YES;
                    self.sendMessageButton.layer.borderWidth = 0;
                    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                    [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                    [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                }
                if (model.status == 3) {
                    self.sendMessageButton.enabled = YES;
                    self.sendMessageButton.layer.borderWidth = 0;
                    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                    [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                    [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                }
                if (model.status == 4) {
                    self.sendMessageButton.enabled = NO;
                    self.sendMessageButton.layer.borderWidth = 0;
                    [self.sendMessageButton setTitle:@"礼物领取成功" forState:UIControlStateNormal];
                    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                    [self.sendMessageButton setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                }
            }
            if (model.photoStatus == 3) {
                self.sendMessageButton.enabled = YES;
                self.sendMessageButton.layer.borderWidth = 0;
                self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
        }else{
            if (model.photoStatus == 0) {
                self.sendMessageButton.enabled = YES;
                self.sendMessageButton.layer.borderWidth = 0;
                self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 1) {
                self.sendMessageButton.enabled = YES;
                self.sendMessageButton.layer.borderWidth = 0;
                self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
            if (model.photoStatus == 2) {
                if (model.status == 2) {
                    self.sendMessageButton.enabled = YES;
                    self.sendMessageButton.layer.borderWidth = 0;
                    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                    [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                    [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                }
                if (model.status == 3) {
                    self.sendMessageButton.enabled = YES;
                    self.sendMessageButton.layer.borderWidth = 0;
                    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                    [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                    [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
                }
                if (model.status == 4) {
                    self.sendMessageButton.enabled = NO;
                    self.sendMessageButton.layer.borderWidth = 0;
                    [self.sendMessageButton setTitle:@"礼物领取成功" forState:UIControlStateNormal];
                    self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#F7F7F7"];
                    [self.sendMessageButton setTitleColor:[UIColor colorWithHexString:@"#CCCCCC"] forState:UIControlStateNormal];
                }
            }
            if (model.photoStatus == 3) {
                self.sendMessageButton.enabled = YES;
                self.sendMessageButton.layer.borderWidth = 0;
                self.sendMessageButton.backgroundColor = [UIColor colorWithHexString:@"#FBE700"];
                [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
                [self.sendMessageButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
            }
        }
    }
    
    // 根据 remark 显示/隐藏“点击查看实物券码”按钮
    if (model.remark.length > 0) {
        self.viewCouponCodeButton.hidden = NO;
    } else {
        self.viewCouponCodeButton.hidden = YES;
    }
    
}

- (void)configureWithType:(GCShitiGiftCellType)type
             giftImageUrl:(NSString *)giftImageUrl
                   giftId:(NSString *)giftId
                 giftName:(NSString *)giftName
                 quantity:(NSInteger)quantity
                    price:(NSString *)price
                  message:(NSString *)message
            recipientName:(NSString *)recipientName
               senderName:(NSString *)senderName
          senderAvatarUrl:(NSString *)senderAvatarUrl {
    
    self.cellType = type;
    
    // 根据类型显示/隐藏不同的UI元素
    BOOL isReceived = (type == GCShitiGiftCellTypeReceived);
    
    // 我收到的布局
    self.senderAvatarImageView.hidden = !isReceived;
    self.senderNameLabel.hidden = !isReceived;
    self.buttonContainerView.hidden = !isReceived;
    self.sendMessageButton.hidden = isReceived;
    self.photoBacktag.hidden = self.photoBackImageView.hidden = isReceived;
    if (_model.photoBack.length <= 0) {
        self.photoBacktag.hidden = self.photoBackImageView.hidden = YES;
    }
    if(MWCache.user.isMale && (self.cellType == GCShitiGiftCellTypeReceived)){
        self.buttonContainerView.hidden = YES;
        self.sendMessageButton.hidden = NO;
        [self.sendMessageButton setTitle:@"领取实物券" forState:UIControlStateNormal];
    }
    
    // 我赠送的布局
    self.recipientNameLabel.hidden = isReceived;
    
    // 更新约束
    if (isReceived) {
        // 我收到的：礼品名称标签在发送者名称下方
        [self.giftNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.senderNameLabel.mas_left).offset(0);
            make.top.equalTo(self.senderNameLabel.mas_bottom).offset(2);
            make.right.lessThanOrEqualTo(self.contentView).offset(-36);
        }];
    } else {
        // 我赠送的：礼品名称标签在接收者名称下方
        [self.giftNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.recipientNameLabel.mas_left).offset(0);
            make.top.equalTo(self.recipientNameLabel.mas_bottom).offset(2);
            make.right.lessThanOrEqualTo(self.contentView).offset(-36);
        }];
    }
    
    // 设置礼品图片
    if (giftImageUrl && giftImageUrl.length > 0) {
        [self.giftImageView sd_setImageWithURL:[NSURL URLWithString:[giftImageUrl gc_imageUrlWithQuality:40]] 
                              placeholderImage:PlaceholderImage_Default];
    } else {
        self.giftImageView.image = PlaceholderImage_Default;
    }
    
    // 设置ID
    if (giftId && giftId.length > 0) {
        self.giftIdLabel.text = [NSString stringWithFormat:@"送礼记录%@", giftId];
        self.giftIdLabel.hidden = NO;
        // 触发布局更新以应用圆角背景
        [self setNeedsLayout];
        [self layoutIfNeeded];
    } else {
        self.giftIdLabel.hidden = YES;
        if (self.giftIdLabelBackgroundView) {
            self.giftIdLabelBackgroundView.hidden = YES;
        }
    }
    
    // 设置名称
    if (isReceived) {
        // 我收到的：显示发送者名称
        if (senderName && senderName.length > 0) {
            self.senderNameLabel.text = [NSString stringWithFormat:@"%@ 送给您", senderName];
        } else {
            self.senderNameLabel.text = @"送给您";
        }
        
        // 设置发送者头像
        if (senderAvatarUrl && senderAvatarUrl.length > 0) {
            [self.senderAvatarImageView sd_setImageWithURL:[NSURL URLWithString:[senderAvatarUrl gc_imageUrlWithQuality:40]] 
                                          placeholderImage:PlaceholderImage_Default];
        } else {
            self.senderAvatarImageView.image = PlaceholderImage_Default;
        }
    } else {
        // 我赠送的：显示接收者名称
        if (recipientName && recipientName.length > 0) {
            self.recipientNameLabel.text = [NSString stringWithFormat:@"给%@ 赠送了", recipientName];
        } else {
            self.recipientNameLabel.text = @"赠送了";
        }
    }
    
    // 设置礼品名称和数量
    NSString *giftNameText = giftName ?: @"";
    NSString *quantityText = quantity > 0 ? [NSString stringWithFormat:@"X%ld", (long)quantity] : @"";
    quantityText = @"";
    if (giftNameText.length > 0 && quantityText.length > 0) {
        self.giftNameLabel.text = [NSString stringWithFormat:@"%@ %@", giftNameText, quantityText];
    } else if (giftNameText.length > 0) {
        self.giftNameLabel.text = giftNameText;
    } else {
        self.giftNameLabel.text = @"";
    }
    
    // 设置价格
    if (price.length > 0) {
        self.priceLabel.text = [NSString stringWithFormat:@"活动价：%@积分", price];
    } else {
        self.priceLabel.text = @"";
    }
    if (MWCache.user.gender == GCGenderTypeMale) {
        self.priceLabel.text = @"";
    }
    
    self.messageLabel.text = @"寄语:";
    // 设置寄语
    if (message && message.length > 0) {
        self.messageTLabel.text = [NSString stringWithFormat:@"%@", message];
    } else {
        self.messageTLabel.text = @"";
    }
}

#pragma mark - Actions

- (void)sendMessageButtonTapped:(UIButton *)sender {
//    self.cellType = type;
//    
//    // 根据类型显示/隐藏不同的UI元素
//    BOOL isReceived = (type == GCShitiGiftCellTypeReceived);
    if(MWCache.user.isMale && (self.cellType == GCShitiGiftCellTypeReceived)){
        if ([self.delegate respondsToSelector:@selector(shitiGiftCellDidTapUploadImage:)]) {
            [self.delegate shitiGiftCellDidTapUploadImage:self];
        }
    }else{
        if ([self.delegate respondsToSelector:@selector(shitiGiftCellDidTapSendMessage:)]) {
            [self.delegate shitiGiftCellDidTapSendMessage:self];
        }
    }
}

- (void)viewCouponCodeButtonTapped:(UIButton *)sender {
    // 点击“点击查看实物券码”按钮，后续根据需求补充实现
    if (self.model.remark.length <= 0) {
        return;
    }
    
    UIView *rootView = self.window;
    if (!rootView) {
        rootView = UIApplication.sharedApplication.keyWindow;
    }
    if (!rootView) {
        return;
    }
    
    GCshitiCodeView *codeView = [[GCshitiCodeView alloc] initWithFrame:rootView.bounds];
    codeView.model = self.model;
    [codeView showInView:rootView];
}

- (void)btn1_lingquTapped:(UIButton *)sender {
    // 领取实物券点击埋点：kind = 1
    if (self.model) {
        NSDictionary *ext = @{
            @"gender": MWCache.user.gender == GCGenderTypeMale ? @(1) : @(11),
            @"uid": @(MWCache.user.userId),
            @"kind": @(1),
            @"giftId": @(self.model.rId)
        };
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_exchange_click rtcExt:ext targetId:self.model.targetId];
    }
    if ([self.delegate respondsToSelector:@selector(shitiGiftCellDidTapUploadImage:)]) {
        [self.delegate shitiGiftCellDidTapUploadImage:self];
    }
}

- (void)btn2_duihuanTapped:(UIButton *)sender {
    // 我要兑换点击埋点：kind = 2
    if (self.model) {
        NSDictionary *ext = @{
            @"gender": MWCache.user.gender == GCGenderTypeMale ? @(1) : @(11),
            @"uid": @(MWCache.user.userId),
            @"kind": @(2),
            @"giftId": @(self.model.rId)
        };
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_exchange_click rtcExt:ext targetId:self.model.targetId];
    }
    if ([self.delegate respondsToSelector:@selector(shitiGiftCellDidTapContactService:)]) {
        [self.delegate shitiGiftCellDidTapContactService:self];
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    
    // 设置 giftIdLabel 的背景视图，左上和右下圆角为13，文字左右内边距5像素
    if (self.giftIdLabel && !self.giftIdLabel.hidden && self.giftIdLabelBackgroundView) {
        [self.giftIdLabel layoutIfNeeded];
        
        CGRect labelFrame = self.giftIdLabel.frame;
        // 如果 frame 有效，则设置背景视图
        if (labelFrame.size.width > 0 && labelFrame.size.height > 0) {
            // 背景视图比 label 宽 10 像素（左右各 5 像素内边距）
            // 背景视图的左边 = label 的左边 - 5，宽度 = label 宽度 + 10
            CGRect backgroundFrame = CGRectMake(labelFrame.origin.x - 5, 
                                                labelFrame.origin.y, 
                                                labelFrame.size.width + 10, 
                                                labelFrame.size.height);
            
            // 更新背景视图的 frame
            CGRect currentBackgroundFrame = self.giftIdLabelBackgroundView.frame;
            if (!CGRectEqualToRect(currentBackgroundFrame, backgroundFrame)) {
                self.giftIdLabelBackgroundView.frame = backgroundFrame;
            }
            self.giftIdLabelBackgroundView.hidden = NO;
            
            // 只在 bounds 变化时更新 mask
            CGRect currentBounds = self.giftIdLabelBackgroundView.bounds;
            CAShapeLayer *existingMask = (CAShapeLayer *)self.giftIdLabelBackgroundView.layer.mask;
            if (!existingMask || !CGRectEqualToRect(existingMask.frame, currentBounds)) {
                // 设置圆角：左上和右下为13
                UIBezierPath *roundedPath = [UIBezierPath bezierPathWithRoundedRect:currentBounds
                                                                  byRoundingCorners:UIRectCornerTopLeft | UIRectCornerBottomRight
                                                                        cornerRadii:CGSizeMake(13, 13)];
                CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
                maskLayer.frame = currentBounds;
                maskLayer.path = roundedPath.CGPath;
                self.giftIdLabelBackgroundView.layer.mask = maskLayer;
            }
            
            // 确保背景视图在 label 下面，紧挨着 label，且 label 在最上层
            // 首先确保背景视图在 backgroundImageView 之上
            if (self.giftIdLabelBackgroundView.superview != self.contentView) {
                [self.contentView addSubview:self.giftIdLabelBackgroundView];
            }
            // 确保背景视图在 backgroundImageView 之上，但在 label 下面
            [self.contentView insertSubview:self.giftIdLabelBackgroundView aboveSubview:self.backgroundImageView];
            [self.contentView insertSubview:self.giftIdLabelBackgroundView belowSubview:self.giftIdLabel];
            // 确保 label 在最上层
            [self.contentView bringSubviewToFront:self.giftIdLabel];
        }
    } else if (self.giftIdLabelBackgroundView) {
        self.giftIdLabelBackgroundView.hidden = YES;
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];
    // 不显示选中状态
}

@end


