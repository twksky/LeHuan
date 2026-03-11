//
//  GCEditInfoBaseTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoBaseTableViewCell_MY7.h"


@interface QX9_GCEditInfoBaseTableViewCell_MY7 ()

@end
@implementation QX9_GCEditInfoBaseTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        
        [self configBaseUI];
    }
    return self;
}

#pragma mark -- UI

-(void)configBaseUI{
    
    [self.contentView addSubview:self.cornerView];
    UIView *cornerView = self.cornerView;
    
   

    [self.contentView addSubview:self.mainLab];
    [cornerView addSubview:self.subLab];
    [cornerView addSubview:self.arrowImg];
    [cornerView addSubview:self.lineView];

}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    _itemModel = itemModel;
    self.mainLab.text = itemModel.mainTitle;
    self.subLab.text = itemModel.subTitle;
    self.arrowImg.hidden = itemModel.isHideArrow;
    self.awardLab.text = itemModel.award;
    self.awardLab.hidden = itemModel.award.length > 0 ? NO : YES;
    
    if (itemModel.isUnFinish) {
        self.subLab.textColor = Color(@"#333333");
    }
    else{
        // 用户昵称
        if (itemModel.itemType == GCEditInfoItemTypeNickname) {
            self.subLab.textColor = GCColor_Text4;
        }
        else{
            self.subLab.textColor = GCColor_Text4;
        }
    }
    
    _lineImgV.hidden = YES;
}

#pragma mark -- lazy


- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = UIColor.whiteColor;
        _cornerView.layer.masksToBounds = YES;
    }
    return _cornerView;
}

/** mainLab */
-(UILabel *)mainLab{
    if (!_mainLab) {
        _mainLab = [UILabel new];
        _mainLab.textColor = Color(@"#333333");
        _mainLab.font = Fnt(16);
    
        
    }
    return _mainLab;
}
/** subLab */
-(UILabel *)subLab{
    if (!_subLab) {
        _subLab = [UILabel new];
        _subLab.textAlignment = 2;
        _subLab.textColor = GCColor_Text4;
        _subLab.font = Fnt(14);
       
        
    }
    return _subLab;
}

- (UIImageView *)arrowImg {
    if (!_arrowImg) {
        _arrowImg = [[UIImageView alloc] init];
        _arrowImg.userInteractionEnabled = YES;
        _arrowImg.image = [UIImage imageNamed:@"userInfoRightArrow"];
       
        
    }
    return _arrowImg;
}

/** lineView */
- (UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColor_Cell_Line;
       
        
    }
    return _lineView;
}
    
-(UILabel *)placeLb
{
    if (!_placeLb) {
        _placeLb = UILabel.new;
        _placeLb.textColor = Color(@"#B6B6B6");
        _placeLb.font = Fnt(12);
    }
    return _placeLb;
}
/** awardLab */
/*
-(YYLabel *)awardLab{
    if (!_awardLab) {
        _awardLab = [YYLabel new];
        _awardLab.textColor = GCColor_Main;
        _awardLab.font = Fnt(10);
        _awardLab.textContainerInset = UIEdgeInsetsMake(0, 6, 0, 6);
        GCViewRadius(_awardLab, 6);
        _awardLab.backgroundColor = Color(@"F53A67,0.1");
        [self.contentView addSubview:_awardLab];
        
    }
    return _awardLab;
}*/

- (UILabel *)awardLab
{
    if (!_awardLab) {
        _awardLab = UILabel.new;
        _awardLab.textColor = Color(@"#9A32FF");
        _awardLab.font = Fnt(10);
        
       // _awardLab.backgroundColor = Color(@"#FFDFEE");
    }
    
    return _awardLab;
}


- (UIImageView *)lineImgV
{
    if (!_lineImgV) {
        _lineImgV = UIImageView.new;
        _lineImgV.backgroundColor = Color(@"#FF9BCA");
        
    }
    return _lineImgV;
}



@end
