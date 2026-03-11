//
//  GCAriDropDetailGiftView.m
//  GCIM
//
//  Created by pst on 2022/3/25.
//

#import "QX9_GCAriDropDetailGiftView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCCommonDatabase.h>

@interface QX9_GCAriDropDetailGiftView_MY7()
/* 背景图 */
@property(nonatomic,strong)UIView *bgView;
/* 金币icon */
@property(nonatomic,strong)UIImageView *iconImg;
/* 金币 */
@property(nonatomic,strong)UILabel *iconLab;

/// 礼物视图数组
@property (nonatomic, strong) NSMutableArray * gitfsViewArr;
@end

@implementation QX9_GCAriDropDetailGiftView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    [self bgView];
    [self iconImg];
    [self iconLab];
}

#pragma mark - action
-(void)setModel:(QX9_GCAirdropDetailModel_MY7 *)model{
    _model = model;
    
    // 金币数量
    self.iconLab.text = [NSString stringWithFormat:@"%lld",model.record.totalCoinNum/100];
    
    // 礼物列表
    [self.gitfsViewArr makeObjectsPerformSelector:@selector(removeFromSuperview)];
    [self.gitfsViewArr removeAllObjects];
    
    UIView * previousView = nil;
    for (int i = 0; i < model.info.items.count; i ++) {
        GCAirdropGiftItem * gitfItem = model.info.items[i];
        GCGiftModel * gitfModel = [GCCommonDatabase getGiftWithGid:gitfItem.giftId];
        UIView * itemV = [self giftItemWithImageUrl:gitfModel.staticSrc num:gitfItem.num];
        
        [self.bgView addSubview:itemV];
        [self.gitfsViewArr addObject:itemV];
        [itemV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(16);
            make.centerY.offset(0);
            if (previousView) {
                make.left.equalTo(previousView.mas_right).offset(8);
            } else {
                make.left.equalTo(self.iconLab.mas_right).mas_offset(8);
            }
            if (i == model.info.items.count - 1) {
                make.right.mas_equalTo(-16);
            }
        }];
        previousView = itemV;
    }
}
/// 礼物项
/// @param imageUrl 图片
/// @param num 数量
- (UIView *)giftItemWithImageUrl:(NSString *)imageUrl num:(int32_t)num {
    UIImageView * giftV = [UIImageView new];
    [giftV sd_setImageWithURL:[NSURL URLWithString:[imageUrl gc_imageUrlWithQuality:60]] placeholderImage:PlaceholderImage_Default];
    
    YYLabel * numLab = [YYLabel new];
    numLab.text =  [NSString stringWithFormat:@"x%d",num];
    numLab.font = GCFont_GilroyMedium(8);
    numLab.textColor = GCColor_Text2;
    numLab.textContainerInset = UIEdgeInsetsMake(0, 1.5, 0, 1.5);
    numLab.preferredMaxLayoutWidth = 30;
    numLab.numberOfLines = 0;
    numLab.backgroundColor = GCColorFromString(@"FFDF6F");
    numLab.layer.cornerRadius = 4;
    numLab.clipsToBounds = YES;
    
    [giftV addSubview:numLab];
    [numLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(6);
        make.top.offset(-2);
        make.height.mas_equalTo(8);
    }];
    
    return giftV;
}
#pragma mark - lazy
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = GCColorFromString(@"DBE8F4");
        GCViewRadius(_bgView, 9);
        [self addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _bgView;
}
-(UIImageView *)iconImg{
    if (!_iconImg) {
        _iconImg = [UIImageView new];
        _iconImg.contentMode = UIViewContentModeScaleAspectFill;
        _iconImg.image = [GCIMModuleService imageNamed:@"airdrop_detail_coin"];
        [self addSubview:_iconImg];
        [_iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.left.mas_equalTo(6);
            make.centerY.equalTo(self.bgView.mas_centerY);
        }];
    }
    return _iconImg;
}
-(UILabel *)iconLab{
    if (!_iconLab) {
        _iconLab = [UILabel new];
        _iconLab.textColor = GCColor_Text2;
        _iconLab.font = GCFont_Bold(12);
        [self addSubview:_iconLab];
        [_iconLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.iconImg.mas_right).mas_offset(3);
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.height.mas_equalTo(14);
        }];
    }
    return _iconLab;
}

- (NSMutableArray *)gitfsViewArr {
    if (!_gitfsViewArr) {
        _gitfsViewArr = [[NSMutableArray alloc] init];
    }
    return _gitfsViewArr;
}
@end
