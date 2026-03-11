//
//  GCAirDropCell.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/3/25.
//

#import "QX9_GCAirDropCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/GCCommonDatabase.h>

@interface QX9_GCAirDropCell_MY7 ()

//数据
@property (nonatomic, strong) GCAirdropItem *  data;

/// 背景
@property (nonatomic, strong) UIView * bgV;
/// 空投名称
@property (nonatomic, strong) UIImageView * nameImgV;

/// 金币图标
@property (nonatomic, strong) UIImageView * coinImgV;

/// 金币数量
@property (nonatomic, strong) UILabel * coinNumLab;


/// 礼物视图数组
@property (nonatomic, strong) NSMutableArray * gitfsViewArr;



@end


@implementation QX9_GCAirDropCell_MY7

/// 设置数据展示
/// @param data 数据
- (void)setCellData:(GCAirdropItem *)data {
    
    _data = data;

    __weak typeof(self.nameImgV) weakNameImgV = self.nameImgV;
    [self.nameImgV sd_setImageWithURL:[NSURL URLWithString:[data.pic gc_imageUrlWithQuality:40]] placeholderImage:nil completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        
        if (image) {
            [weakNameImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.offset(13);
                make.left.offset(12);
                make.height.mas_equalTo(15);
                make.width.mas_equalTo(@(15.0*(image.size.width/image.size.height)));
            }];
        }
        
    }];
    
    
    //空投金额计算
    int64_t totalPrice = 0;
    
    //礼物列表
    data.items = [[data.items reverseObjectEnumerator] allObjects];
    
    [self.gitfsViewArr makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.gitfsViewArr removeAllObjects];
    
    UIView * previousView = nil;
    for (GCAirdropGiftItem * gitfItem in data.items) {
        GCGiftModel * gitfModel = [GCCommonDatabase getGiftWithGid:gitfItem.giftId];
        UIView * itemV = [self giftItemWithImageUrl:gitfModel.staticSrc num:gitfItem.num];
        
        totalPrice += gitfItem.num*gitfModel.coin;
        
        [self.bgV addSubview:itemV];
        [self.gitfsViewArr addObject:itemV];
        [itemV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(30);
            make.centerY.offset(0);
            if (previousView) {
                make.right.equalTo(previousView.mas_left).offset(-10);
            } else {
                make.right.offset(-10);
            }
        }];
        previousView = itemV;
    }
    
   
    self.coinNumLab.text = [NSString stringWithFormat:@"%d",totalPrice/100];
    
   
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    self.contentView.backgroundColor = [UIColor clearColor];
    self.backgroundColor = [UIColor clearColor];
    
    [self.contentView addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.offset(16);
        make.right.offset(-16);
        make.bottom.offset(-10);
        make.height.mas_equalTo(60);
    }];
    self.bgV.layer.cornerRadius = 10;
    self.bgV.clipsToBounds = YES;
    
    
    [self.bgV addSubview:self.nameImgV];
    [self.nameImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(12);
        make.left.offset(13);
        make.height.mas_equalTo(15);
        make.width.mas_equalTo(@47);
    }];
    
    [self.bgV addSubview:self.coinImgV];
    [self.coinImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(-16);
        make.left.equalTo(self.nameImgV);
        make.height.width.mas_equalTo(12);
    }];
    
    [self.bgV addSubview:self.coinNumLab];
    [self.coinNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.coinImgV);
        make.left.equalTo(self.coinImgV.mas_right);
    }];
    
    
}


/// 礼物项
/// @param imageUrl 图片
/// @param num 数量
- (UIView *)giftItemWithImageUrl:(NSString *)imageUrl num:(int32_t)num {
    UIImageView * giftV = [UIImageView new];
    [giftV sd_setImageWithURL:[NSURL URLWithString:[imageUrl gc_imageUrlWithQuality:60]] placeholderImage:PlaceholderImage_Default];
    
    YYLabel * numLab = [YYLabel new];
    numLab.text =  [NSString stringWithFormat:@"x%d",num];
    numLab.font = GCFont_GilroyBold(8);
    numLab.textColor = GCColor_Text2;
    numLab.textContainerInset = UIEdgeInsetsMake(0, 3.5, 0, 3.5);
    numLab.preferredMaxLayoutWidth = 30;
    numLab.numberOfLines = 0;
    numLab.backgroundColor = GCColorFromString(@"FFDF6F");
    numLab.layer.cornerRadius = 5;
    numLab.clipsToBounds = YES;
    
    [giftV addSubview:numLab];
    [numLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(3);
        make.top.offset(-3);
    }];
    
    return giftV;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    
    if (!selected) {
        self.bgV.backgroundColor = [UIColor whiteColor];
        self.bgV.layer.borderWidth = 0;
    } else {
        self.bgV.backgroundColor = GCColorFromString(@"CBE0FF");
        self.bgV.layer.borderColor = GCColorFromString(@"2C7AEF").CGColor;
        self.bgV.layer.borderWidth = 2;
        
    }
    
    
}

#pragma mark- Getting

- (UIView *)bgV {
    if (!_bgV) {
        _bgV = [[UIView alloc] init];
    }
    return _bgV;
}


- (UIImageView *)nameImgV {
    if (!_nameImgV) {
        _nameImgV = [[UIImageView alloc] init];
    }
    return _nameImgV;
}


- (UIImageView *)coinImgV {
    if (!_coinImgV) {
        _coinImgV = [[UIImageView alloc] init];
        _coinImgV.image = [GCIMModuleService imageNamed:@"im_chat_gift_gold"];
    }
    return _coinImgV;
}


- (UILabel *)coinNumLab {
    if (!_coinNumLab) {
        _coinNumLab = [[UILabel alloc] init];
        _coinNumLab.textColor = GCColor_Text2;
        _coinNumLab.font = GCFont_GilroyBold(12);
    }
    return _coinNumLab;
}



- (NSMutableArray *)gitfsViewArr {
    if (!_gitfsViewArr) {
        _gitfsViewArr = [[NSMutableArray alloc] init];
    }
    return _gitfsViewArr;
}



@end
