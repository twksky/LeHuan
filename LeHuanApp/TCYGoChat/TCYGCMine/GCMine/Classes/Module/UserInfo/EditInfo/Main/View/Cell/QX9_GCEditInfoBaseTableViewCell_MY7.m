//
//  GCEditInfoBaseTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoBaseTableViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCEditInfoBaseTableViewCell_MY7 ()

@end
@implementation QX9_GCEditInfoBaseTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        [self configBaseUI];
    }
    return self;
}

#pragma mark -- UI

-(void)configBaseUI{
    [self mainLab];
    [self subLab];
    [self arrowImg];
    [self lineView];
    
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
        self.subLab.textColor = GCColor_Main;
    }
    else{
        // 用户昵称
        if (itemModel.itemType == GCEditInfoItemTypeNickname) {
            if ([MWCache.user getRedNameRights]) {
                self.subLab.textColor = GCColor_Main;
            }
            else{
                self.subLab.textColor = GCColor_Text4;
            }
        }
        else{
            self.subLab.textColor = GCColor_Text4;
        }
    }
}

#pragma mark -- lazy

/** mainLab */
-(UILabel *)mainLab{
    if (!_mainLab) {
        _mainLab = [UILabel new];
        _mainLab.textColor = GCColor_Text1;
        _mainLab.font = GCFont_Regular(16);
        [self.contentView addSubview:_mainLab];
        
    }
    return _mainLab;
}
/** subLab */
-(UILabel *)subLab{
    if (!_subLab) {
        _subLab = [UILabel new];
        _subLab.textAlignment = 2;
        _subLab.textColor = GCColor_Text4;
        _subLab.font = GCFont_Regular(14);
        [self.contentView addSubview:_subLab];
        
    }
    return _subLab;
}

- (UIImageView *)arrowImg {
    if (!_arrowImg) {
        _arrowImg = [[UIImageView alloc] init];
        _arrowImg.userInteractionEnabled = YES;
        _arrowImg.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
        [self.contentView addSubview:self.arrowImg];
        
    }
    return _arrowImg;
}

/** lineView */
- (UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColor_Cell_Line;
        [self.contentView addSubview:_lineView];
        
    }
    return _lineView;
}
/** awardLab */
-(YYLabel *)awardLab{
    if (!_awardLab) {
        _awardLab = [YYLabel new];
        _awardLab.textColor = GCColor_Main;
        _awardLab.font = GCFont_Regular(10);
        _awardLab.textContainerInset = UIEdgeInsetsMake(0, 6, 0, 6);
        GCViewRadius(_awardLab, 6);
        _awardLab.backgroundColor = GCColorFromStringA(@"F53A67", 0.05);
        [self.contentView addSubview:_awardLab];
        
    }
    return _awardLab;
}


@end
