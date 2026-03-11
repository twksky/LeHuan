//
//  GCGiftMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCGiftMessageTableViewCell_MY7.h"
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCGiftMessageTableViewCell_MY7 ()
/** 礼物图片 */
@property (nonatomic, strong) UIButton *giftBtn;

//@property (nonatomic, strong) UIImageView *giftImgView;
///收到/发出 礼物
@property (nonatomic, strong) UILabel     *tipLab;
/** 名称*数量 （金币数（盲盒时显示）） */
@property (nonatomic, strong) UILabel     *contentLab;

@property (nonatomic, strong) UIButton * enterBtn;
@end

@implementation QX9_GCGiftMessageTableViewCell_MY7

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self setupUI];
    }
    return self;
}


- (void)setupUI
{
    [self.boxView addSubview:self.giftBtn];
    [self.boxView addSubview:self.tipLab];
    [self.boxView addSubview:self.contentLab];
    self.enterBtn.frame = CGRectMake(0, 0, 110, 22);
    [self.boxView addSubview:self.enterBtn];
   // [self.enterBtn setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    //[self.enterBtn setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
    //[self.contentLab setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisHorizontal)];
    [self.enterBtn mas_makeConstraints:^(MASConstraintMaker *make) {

        make.width.equalTo(@(110));
        make.left.equalTo(self.boxView.mas_left).offset(12);
        make.right.equalTo(self.boxView.mas_right).offset(-12);
        make.height.mas_equalTo(22);
        make.bottom.equalTo(self.boxView.mas_bottom).offset(-8);
    }];
    
    
}


- (UIButton *)giftBtn
{
    if(!_giftBtn){
        _giftBtn = UIButton.new;
        _giftBtn.imageView.contentMode = UIViewContentModeScaleAspectFill;
        [_giftBtn roundCornerRadius:23 borderWidth:0 borderColor:nil];
        _giftBtn.backgroundColor = GCColor_Line;
        
    }
    return _giftBtn;
}

- (UILabel *)tipLab
{
    if(!_tipLab){
        _tipLab = UILabel.new;
        _tipLab.font = GCFont_Medium(12);
        _tipLab.textColor = [UIColor colorWithHexString:@"#272727"];
    }
    return _tipLab;
}

- (UILabel *)contentLab
{
    if(!_contentLab){
        _contentLab = UILabel.new;
        _contentLab.font =GCFont_Medium(8);
        _contentLab.textColor = [UIColor colorWithHexString:@"#272727"];
    }
    return _contentLab;
}

- (UIButton *)enterBtn
{
    if(!_enterBtn){
        _enterBtn = UIButton.new;
        [_enterBtn roundCornerRadius:4 borderWidth:0 borderColor:nil];
        _enterBtn.titleLabel.font = GCFont_Medium(10);
        [_enterBtn addTarget:self action:@selector(clickGift) forControlEvents:UIControlEventTouchUpInside];
    }
    return _enterBtn;
}






#pragma mark - public
- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath{
    
    [super attachData:data atIndexPath:indexPath];
    
//    [self.boxView mas_updateConstraints:^(MASConstraintMaker *make) {
//        make.width.equalTo(@(134));
////        make.bottom.offset(content.answerToMsgId > 0 ? -20 : -btnBg_H-20 - 10);
//    }];
    
//    CGFloat space = GCMessageStyle.cell_space_H;
//
//    CGFloat top = data.showCellTime ? (GCMessageStyle.cell_space_H + GCMessageStyle.time_H) : 0;
//    top += data.style.nickName_H;
//    space += top;
    //CGFloat box_H = data.style.cell_H - space;
    
    GCGiftMessageContent *content = data.content;
    if (content.userId == MWCache.user.userId) {
        if (content.giftModel.type == GCGiftTypeShiti) {
            self.tipLab.text = @"收到实物礼物";
        }else{
            self.tipLab.text = @"收到礼物";
        }
    } else {
        if (content.giftModel.type == GCGiftTypeShiti) {
            self.tipLab.text = @"发出实物礼物";
        }else{
            self.tipLab.text = @"发出礼物";
        }
    }
    CGFloat centerOffsetY = 4;
    
    GCGiftModel *giftModel = [GCGiftModel yy_modelWithJSON:content.gift];
    GCGiftModel *realGift =  giftModel.type == GCGiftTypeBindBox ? giftModel.realGift : giftModel;
    [self.giftBtn sd_setImageWithURL:[NSURL URLWithString:[realGift.staticSrc gc_imageUrlWithQuality:40]] forState:UIControlStateNormal placeholderImage:PlaceholderImage_Default];
    if (data.isSender) {
        self.tipLab.textAlignment = NSTextAlignmentRight;
        self.contentLab.textAlignment = NSTextAlignmentRight;
        [self.giftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.boxView.mas_top).offset(8);
            make.right.equalTo(self.boxView.mas_right).offset(-8);
            make.width.height.mas_equalTo(46);
        }];
        
        [self.tipLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.giftBtn.mas_left).offset(-10);
            make.bottom.equalTo(self.giftBtn.mas_centerY).offset(-centerOffsetY);
            make.height.mas_equalTo(14);
        }];
        
        [self.contentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.tipLab.mas_right);
            make.top.equalTo(self.giftBtn.mas_centerY).offset(centerOffsetY);
            make.height.mas_equalTo(14);
            make.left.equalTo(self.boxView.mas_left).offset(12);
        }];
        
//        [self.boxView mas_remakeConstraints:^(MASConstraintMaker *make) {
//            make.right.equalTo(self.avaterView.mas_left).offset(-8);
//            make.width.equalTo(@(134));
//            make.height.offset(box_H);
//            make.top.offset(top);
//        }];
        
        self.enterBtn.backgroundColor = UIColor.whiteColor;
        if (content.giftModel.type == GCGiftTypeShiti) {
            [self.enterBtn setTitle:@"继续送实物礼物" forState:UIControlStateNormal];
            [self.enterBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                make.width.equalTo(@(120));
            }];
        }else{
            [self.enterBtn setTitle:@"继续送礼" forState:UIControlStateNormal];
            [self.enterBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                make.width.equalTo(@(110));
            }];
        }
        
        [self.enterBtn setTitleColor:[UIColor colorWithHexString:@"#F44185"] forState:UIControlStateNormal];
        
    } else {
        self.tipLab.textAlignment = NSTextAlignmentLeft;
        self.contentLab.textAlignment = NSTextAlignmentLeft;
        
        [self.giftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.boxView.mas_top).offset(8);
            make.left.equalTo(self.boxView.mas_left).offset(8);
            make.width.height.mas_equalTo(46);
        }];
        
        [self.tipLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.giftBtn.mas_right).offset(10);
            make.bottom.equalTo(self.giftBtn.mas_centerY).offset(-centerOffsetY);
            make.height.mas_equalTo(14);
        }];
        
        [self.contentLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.tipLab.mas_left);
            make.top.equalTo(self.giftBtn.mas_centerY).offset(centerOffsetY);
            make.height.mas_equalTo(14);
            make.right.equalTo(self.boxView.mas_right).offset(-12);
        }];
        
        
        self.enterBtn.backgroundColor = [UIColor colorWithHexString:@"#F44185"];
        if (content.giftModel.type == GCGiftTypeShiti) {
            [self.enterBtn setTitle:@"回馈实物礼物" forState:UIControlStateNormal];
            [self.enterBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                make.width.equalTo(@(120));
            }];
        }else{
            [self.enterBtn setTitle:@"回馈礼物" forState:UIControlStateNormal];
            [self.enterBtn mas_updateConstraints:^(MASConstraintMaker *make) {
                make.width.equalTo(@(110));
            }];
        }
        
        [self.enterBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];

    }
    
    
    NSString *strContent = [NSString stringWithFormat:@"%@*%d",realGift.name,content.num];
    
    self.contentLab.text = strContent;
    
}

    

- (void)clickGift{
    if ([self.delegate respondsToSelector:@selector(didSelectShowGiftView:)]) {
        [self.delegate didSelectShowGiftView:self];
    }
    
        
}
@end
