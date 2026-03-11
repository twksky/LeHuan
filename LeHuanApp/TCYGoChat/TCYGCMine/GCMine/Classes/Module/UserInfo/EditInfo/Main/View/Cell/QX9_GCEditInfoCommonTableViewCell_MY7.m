//
//  GCEditInfoCommonTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoCommonTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCEditInfoCommonTableViewCell_MY7 ()
/** 二维码 */
@property (nonatomic, strong) UIImageView *qrcodeImg;
@end

@implementation QX9_GCEditInfoCommonTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    
    // 主标题
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(16);
        make.bottom.mas_equalTo(-16);
        make.height.mas_equalTo(22);
        make.width.mas_equalTo(100);
    }];
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.left.equalTo(self.mainLab.mas_right);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
    // 分割线
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.height.mas_equalTo(0.5);
        make.bottom.right.mas_equalTo(self.contentView);
    }];
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    // 二维码
    [self.qrcodeImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(12);
    }];
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    if (itemModel.itemType == GCEditInfoItemTypeQRCode) {
        self.qrcodeImg.hidden = NO;
    }
    else{
        self.qrcodeImg.hidden = YES;
    }
    
}
#pragma mark -- lazy

/** qrcodeImg */
-(UIImageView *)qrcodeImg{
    if (!_qrcodeImg) {
        _qrcodeImg = [UIImageView new];
        _qrcodeImg.image = [GCMineModuleService imageNamed:@"mine_edit_info_qrcode"];
        [self.contentView addSubview:_qrcodeImg];
        
    }
    return _qrcodeImg;
}
@end
